#!/usr/bin/env bash
# rollback-task.sh — dry-run or apply a rollback of a task's commits.
#
# Finds commits recorded in the task journal (.hermes/history/) and either
# shows what would be reverted (default) or runs `git revert` (--apply).
# Never force-pushes; never deletes branches without --force.
#
# Usage:
#   rollback-task.sh <task-id | journal-file>              # dry-run
#   rollback-task.sh <task-id | journal-file> --apply      # git revert <commits>
#   rollback-task.sh <task-id | journal-file> --apply --reset  # git reset --hard <base> (DANGEROUS)
#
# Safety: writes a `rollback` event to the journal when --apply is used.
set -euo pipefail

ROOT="$(pwd)"
HISTORY_DIR="$ROOT/.hermes/history"
APPLY=0
RESET=0
TARGET=""

die() { echo "ERROR: $*" >&2; exit 1; }

# Detect a working Python 3.8+ once.
PY=""
if command -v py >/dev/null 2>&1 && py -3 -c 'import sys; sys.exit(0 if sys.version_info >= (3,8) else 1)' >/dev/null 2>&1; then
  PY="py -3"
elif command -v python3 >/dev/null 2>&1 && python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3,8) else 1)' >/dev/null 2>&1; then
  PY="python3"
elif command -v python >/dev/null 2>&1 && python -c 'import sys; sys.exit(0 if sys.version_info >= (3,8) else 1)' >/dev/null 2>&1; then
  PY="python"
fi
[ -n "$PY" ] || die "python 3.8+ not found"

usage() {
  cat <<EOF
Usage: rollback-task.sh <task-id | journal-file> [--apply] [--reset]

  (default)   Dry-run: print commits that would be reverted.
  --apply     Run \`git revert <commits>\` (safe, creates revert commits).
  --apply --reset  Run \`git reset --hard <base>\` (DANGEROUS, loses work).
                  Requires --force confirmation via prompt.

Rollback never force-pushes and never deletes branches.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --apply) APPLY=1 ;;
    --reset) RESET=1 ;;
    -h|--help) usage; exit 0 ;;
    *) [ -n "$TARGET" ] && die "unexpected extra argument: $arg"; TARGET="$arg" ;;
  esac
done

[ -n "$TARGET" ] || { usage; exit 2; }

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  die "not inside a git repository"
fi

# --- find journal ---
JOURNAL=""
if [ -f "$TARGET" ]; then
  JOURNAL="$TARGET"
else
  slug="$($PY -c 'import re,sys; print(re.sub(r"[^a-z0-9]+","-",sys.argv[1].lower()).strip("-"))' "$TARGET" 2>/dev/null || echo "$TARGET")"
  JOURNAL="$(ls -1t "$HISTORY_DIR"/*-"$slug".jsonl 2>/dev/null | head -n1 || true)"
fi
[ -n "$JOURNAL" ] && [ -f "$JOURNAL" ] || die "journal not found for: $TARGET"

# --- extract commits + base from journal ---
read -r COMMITS BASE BRANCH < <($PY - "$JOURNAL" <<'PY'
import json, sys
path = sys.argv[1]
commits = []
branch = ""
with open(path, encoding="utf-8") as fh:
    for line in fh:
        line = line.strip()
        if not line: continue
        try: e = json.loads(line)
        except: continue
        if e.get("commit"): commits.append(e["commit"])
        for c in e.get("commits", []) or []:
            if c not in commits: commits.append(c)
        if e.get("branch") and not branch: branch = e["branch"]
# base: parent of the first commit, if known
base = ""
print(" ".join(commits), base or "", branch or "")
PY
)

COMMITS_ARR=($COMMITS)
if [ "${#COMMITS_ARR[@]}" -eq 0 ]; then
  die "no commits recorded in journal: $JOURNAL"
fi

echo "== HermesCoder rollback =="
echo "Journal: $JOURNAL"
echo "Commits found (${#COMMITS_ARR[@]}):"
for c in "${COMMITS_ARR[@]}"; do
  subj="$(git log -1 --format='%s' "$c" 2>/dev/null || echo '<unknown>')"
  echo "  - $c  $subj"
done
echo "Branch (from journal): ${BRANCH:-<none>}"
echo

# --- dry-run ---
if [ "$APPLY" -ne 1 ]; then
  echo "DRY-RUN (no changes). To apply:"
  echo "  rollback-task.sh \"$TARGET\" --apply"
  echo
  if [ "$RESET" -eq 1 ]; then
    echo "--reset requested: would run: git reset --hard <base>"
    echo "WARNING: dangerous, loses uncommitted work."
  else
    echo "Would run (per commit, oldest first):"
    for c in "${COMMITS_ARR[@]}"; do echo "  git revert --no-edit $c"; done
  fi
  exit 0
fi

# --- apply ---
CURRENT="$(git branch --show-current)"
echo "Current branch: $CURRENT"
if [ "$RESET" -eq 1 ]; then
  echo "WARNING: --reset --apply will run \`git reset --hard\`."
  printf "Type the branch name '%s' to confirm hard reset: " "$CURRENT"
  read -r confirm
  [ "$confirm" = "$CURRENT" ] || die "confirmation mismatch; aborting"
  # find a safe base = parent of oldest commit
  oldest="${COMMITS_ARR[0]}"
  base="$(git rev-parse "$oldest^" 2>/dev/null || true)"
  [ -n "$base" ] || die "cannot resolve parent of oldest commit $oldest"
  echo "Resetting $CURRENT to $base ..."
  git reset --hard "$base"
else
  echo "Reverting ${#COMMITS_ARR[@]} commit(s) (oldest first)..."
  # revert oldest first to minimize conflicts
  for c in $(printf '%s\n' "${COMMITS_ARR[@]}" | tail -r 2>/dev/null || printf '%s\n' "${COMMITS_ARR[@]}" | tac); do
    echo "git revert --no-edit $c"
    git revert --no-edit "$c" || die "revert failed at $c; resolve conflicts and re-run"
  done
fi

# --- record in journal ---
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -x "$SCRIPT_DIR/task-journal.sh" ]; then
  "$SCRIPT_DIR/task-journal.sh" append "$TARGET" rollback info \
    --field commits="$(IFS=,; echo "${COMMITS_ARR[*]}")" \
    --field mode=$([ "$RESET" -eq 1 ] && echo reset || echo revert) \
    --field branch="$CURRENT" >/dev/null 2>&1 || true
fi

echo
echo "Rollback applied. No force-push performed."
echo "To push the revert commits, follow the normal approval flow (config/approval.yaml)."
echo "Status: ROLLBACK_DONE"

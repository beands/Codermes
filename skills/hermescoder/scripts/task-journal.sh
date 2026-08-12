#!/usr/bin/env bash
# task-journal.sh — append/query HermesCoder task journal.
#
# Journal lives in .hermes/history/<YYYYMMDD>-<task-slug>.jsonl (one JSON object per line).
# Used for audit and resume-after-restart.
#
# Subcommands:
#   append  <task-id> <event> [status=info] [--field key=value ...]
#   last                         show last event of the most recent journal
#   list                         list all journals with last status
#   show    <task-id-or-file>    print a journal
#   resume  <task-id-or-file>    print resume context (what is done, what is next)
#
# Safe: only appends to .jsonl files under .hermes/history/. No network, no git writes.
set -euo pipefail

HISTORY_DIR="$(pwd)/.hermes/history"
TODAY="$(date -u +%Y%m%d)"

die() { echo "ERROR: $*" >&2; exit 1; }

# Detect a working Python 3.8+ once. On Windows, `python`/`python3` may be
# Microsoft Store stubs that exit non-zero; prefer `py -3`.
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
Usage: task-journal.sh <command> [args]

Commands:
  append <task-id> <event> [status] [--field key=value ...]
  last
  list
  show   <task-id | journal-file>
  resume <task-id | journal-file>

Events: intake, plan_selected, step_start, step_done, step_failed, verification,
        security_check, report_sent, approval_requested, approval_received,
        git_branch_created, commit, pushed, final_report, rollback, blocked, resumed
EOF
}

json_escape() {
  # Minimal JSON string escape (no external jq dependency).
  $PY -c 'import json,sys; print(json.dumps(sys.argv[1]))' "$1"
}

now_iso() { date -u +%Y-%m-%dT%H:%M:%SZ; }

slugify() {
  # task-id -> file slug: lowercase, non-alnum -> -
  $PY -c 'import re,sys; print(re.sub(r"[^a-z0-9]+","-",sys.argv[1].lower()).strip("-"))' "$1"
}

find_journal() {
  local key="$1"
  # If it's an existing file, use it directly.
  if [ -f "$key" ]; then echo "$key"; return 0; fi
  # If it contains today's date, treat as full filename base.
  local slug
  slug="$(slugify "$key")"
  # Newest matching file.
  local match
  match="$(ls -1t "$HISTORY_DIR"/*-"$slug".jsonl 2>/dev/null | head -n1 || true)"
  if [ -n "$match" ]; then echo "$match"; return 0; fi
  return 1
}

cmd_append() {
  [ "$#" -ge 2 ] || { usage; exit 2; }
  local task_id="$1"; shift
  local event="$1"; shift
  local status="info"
  local task_slug=""
  local extra=""

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --slug) task_slug="$2"; shift 2 ;;
      --field)
        local kv="$2"; shift 2
        local k="${kv%%=*}"; local v="${kv#*=}"
        extra="$extra, $(json_escape "$k"): $(json_escape "$v")"
        ;;
      --slug=*) task_slug="${1#*=}"; shift ;;
      *)
        # First positional after event with no dash => status
        if [ "$status" = "info" ] && [[ "$1" != --* ]]; then status="$1"; shift; fi
        ;;
    esac
  done

  [ -n "$task_slug" ] || task_slug="$(slugify "$task_id")"
  mkdir -p "$HISTORY_DIR"
  local file="$HISTORY_DIR/$TODAY-$task_slug.jsonl"
  local ts; ts="$(now_iso)"

  $PY - "$file" "$ts" "$task_id" "$task_slug" "$event" "$status" "$extra" <<'PY'
import json, sys
path, ts, task_id, task_slug, event, status, extra = sys.argv[1:8]
obj = {"ts": ts, "task_id": task_id, "task_slug": task_slug, "event": event, "status": status}
if extra.strip().lstrip(","):
    obj["_extra"] = extra.strip().lstrip(", ")
line = json.dumps(obj, ensure_ascii=False)
with open(path, "a", encoding="utf-8") as f:
    f.write(line + "\n")
print(line)
PY

  echo "Appended to $file"
}

cmd_last() {
  local f
  f="$(ls -1t "$HISTORY_DIR"/*.jsonl 2>/dev/null | head -n1 || true)"
  [ -n "$f" ] || die "no journal files found in $HISTORY_DIR"
  echo "Journal: $f"
  tail -n1 "$f"
}

cmd_list() {
  [ -d "$HISTORY_DIR" ] || die "no $HISTORY_DIR"
  echo "== Task journals =="
  for f in "$HISTORY_DIR"/*.jsonl; do
    [ -f "$f" ] || continue
    local last count task_id
    last="$(tail -n1 "$f")"
    count="$(wc -l < "$f" | tr -d ' ')"
    task_id="$(printf '%s' "$last" | $PY -c 'import json,sys; print(json.load(sys.stdin).get("task_id","?"))' 2>/dev/null || echo '?')"
    printf "  %s  entries=%s  task=%s\n" "$(basename "$f")" "$count" "$task_id"
  done
}

cmd_show() {
  [ "$#" -ge 1 ] || { usage; exit 2; }
  local f
  f="$(find_journal "$1")" || die "journal not found for: $1"
  echo "== Journal: $f =="
  cat "$f"
}

cmd_resume() {
  [ "$#" -ge 1 ] || { usage; exit 2; }
  local f
  f="$(find_journal "$1")" || die "journal not found for: $1"

  $PY - "$f" <<'PY'
import json, sys
path = sys.argv[1]
entries = []
with open(path, encoding="utf-8") as fh:
    for line in fh:
        line = line.strip()
        if not line: continue
        try: entries.append(json.loads(line))
        except json.JSONDecodeError: continue
if not entries:
    print("EMPTY"); sys.exit(0)
first = entries[0]
last = entries[-1]
task_id = first.get("task_id", "?")
task_slug = first.get("task_slug", "?")
events = [e.get("event") for e in entries]
done_steps = sorted({e["step_id"] for e in entries if e.get("event") in ("step_done","verification") and e.get("step_id")})
failed_steps = sorted({e["step_id"] for e in entries if e.get("event") == "step_failed" and e.get("step_id")})
commits = [e.get("commit") for e in entries if e.get("commit")]
pushed = any(e.get("event") == "pushed" for e in entries)
approved = any(e.get("event") == "approval_received" for e in entries)
print(f"# Resume context for task {task_id} (slug: {task_slug})")
print(f"Journal: {path}")
print(f"Events recorded: {len(entries)}")
print(f"Last event: {last.get('event')} / {last.get('status')}")
print()
print("## Already done")
print(f"- steps completed: {', '.join(done_steps) or 'none'}")
print(f"- steps failed: {', '.join(failed_steps) or 'none'}")
print(f"- approval received: {approved}")
print(f"- pushed: {pushed}")
print(f"- commits: {', '.join(c for c in commits if c) or 'none'}")
print()
print("## Next likely action")
if not done_steps and "plan_selected" not in events:
    print("- Create/select a plan, then start implementation.")
elif failed_steps:
    print(f"- Fix failing steps: {', '.join(failed_steps)}")
elif "verification" not in events:
    print("- Run verification on completed steps.")
elif "security_check" not in events:
    print("- Run security + agentic checks.")
elif not approved:
    print("- Send completion report and wait for approval command.")
elif not pushed:
    print("- After approval: create date-prefixed branch, commit, push.")
else:
    print("- Task looks complete; send final report if not done.")
PY
}

[ "$#" -ge 1 ] || { usage; exit 2; }
sub="$1"; shift
case "$sub" in
  append) cmd_append "$@" ;;
  last)   cmd_last "$@" ;;
  list)   cmd_list "$@" ;;
  show)   cmd_show "$@" ;;
  resume) cmd_resume "$@" ;;
  -h|--help) usage ;;
  *) echo "Unknown command: $sub" >&2; usage; exit 2 ;;
esac

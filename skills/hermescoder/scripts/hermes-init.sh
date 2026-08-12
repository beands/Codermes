#!/usr/bin/env bash
# hermes-init.sh — initializes a local Git project for use with HermesCoder.
#
# Creates: AGENTS.md (from template), .hermes/{state,history,plans}/,
# .hermes/config.yaml, appends HermesCoder entries to .gitignore.
# Detects stack and fills commands placeholders.
#
# Safe: never overwrites existing AGENTS.md or .hermes/config.yaml without --force.
set -euo pipefail

ROOT="$(pwd)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TPL_DIR="$SCRIPT_DIR/init"
FORCE=0
CREATED=()
SKIPPED=()

usage() {
  cat <<EOF
Usage: hermes-init.sh [--force]

Initializes the current directory as a HermesCoder project.
  --force   Overwrite existing AGENTS.md and .hermes/config.yaml.

Requires: git, bash. No network access.
EOF
}

for arg in "$@"; do
  case "$arg" in
    --force) FORCE=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $arg" >&2; usage; exit 2 ;;
  esac
done

echo "== HermesCoder project init =="
echo "Path: $ROOT"
echo

# --- Git check ---
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "BLOCKED: not inside a git repository."
  echo "Run 'git init' first or cd into a git project."
  exit 1
fi

BRANCH="$(git branch --show-current 2>/dev/null || echo unknown)"
echo "Git branch: $BRANCH"
echo

# --- Stack detection ---
detect_stack() {
  local stack=""
  [ -f package.json ] && stack="$stack node"
  { [ -f pyproject.toml ] || [ -f requirements.txt ]; } && stack="$stack python"
  [ -f go.mod ] && stack="$stack go"
  [ -f pubspec.yaml ] && stack="$stack flutter"
  [ -f composer.json ] && stack="$stack php"
  [ -f Cargo.toml ] && stack="$stack rust"
  echo "${stack# }"
}
STACK="$(detect_stack)"
echo "Detected stack: ${STACK:-unknown}"

# --- Commands by stack ---
commands_for_stack() {
  local s="$1"
  case "$s" in
    *node*)
      echo "Install: \`npm install\`"
      echo "Dev: \`npm run dev\`"
      echo "Test: \`npm test\`"
      echo "Lint: \`npm run lint\`"
      echo "Build: \`npm run build\`"
      ;;
    *python*)
      echo "Install: \`pip install -r requirements.txt\` (or \`uv sync\`)"
      echo "Test: \`pytest\`"
      echo "Lint: \`ruff check .\`"
      ;;
    *go*)
      echo "Test: \`go test ./...\`"
      echo "Build: \`go build ./...\`"
      ;;
    *flutter*)
      echo "Test: \`flutter test\`"
      echo "Analyze: \`flutter analyze\`"
      echo "Build: \`flutter build apk --debug\`"
      ;;
    *php*)
      echo "Install: \`composer install\`"
      echo "Test: \`composer test\`"
      ;;
    *rust*)
      echo "Build: \`cargo build\`"
      echo "Test: \`cargo test\`"
      ;;
    *)
      echo "Install: <заполните>"
      echo "Test: <заполните>"
      echo "Build: <заполните>"
      ;;
  esac
}
COMMANDS="$(commands_for_stack "$STACK")"

# --- AGENTS.md ---
if [ -f "$ROOT/AGENTS.md" ] && [ "$FORCE" -ne 1 ]; then
  SKIPPED+=("AGENTS.md (already exists; use --force to overwrite)")
else
  if [ ! -f "$TPL_DIR/AGENTS.md.tpl" ]; then
    echo "ERROR: template not found: $TPL_DIR/AGENTS.md.tpl" >&2
    exit 1
  fi
  # Build commands block with comment prefix
  CMD_BLOCK="$(printf -- "- %s\n" $COMMANDS)"
  # Substitute placeholders
  sed \
    -e "s|__STACK__|${STACK:-unknown}|" \
    -e "s|__APPROVAL_CHANNEL__|agent-chat|" \
    -e "/__COMMANDS__/r /dev/stdin" \
    -e "/__COMMANDS__/d" \
    "$TPL_DIR/AGENTS.md.tpl" <<<"$CMD_BLOCK" > "$ROOT/AGENTS.md"
  CREATED+=("AGENTS.md")
fi

# --- .hermes directories ---
for d in .hermes/state .hermes/history .hermes/plans; do
  if [ -d "$ROOT/$d" ]; then
    SKIPPED+=("$d (exists)")
  else
    mkdir -p "$ROOT/$d"
    CREATED+=("$d/")
  fi
done

# --- .hermes/config.yaml ---
if [ -f "$ROOT/.hermes/config.yaml" ] && [ "$FORCE" -ne 1 ]; then
  SKIPPED+=(".hermes/config.yaml (exists; use --force to overwrite)")
else
  if [ -f "$TPL_DIR/project-config.yaml.tpl" ]; then
    cp "$TPL_DIR/project-config.yaml.tpl" "$ROOT/.hermes/config.yaml"
    CREATED+=(".hermes/config.yaml")
  fi
fi

# --- .gitignore append ---
GITIGNORE_MARKER="# --- HermesCoder local state"
if [ -f "$ROOT/.gitignore" ] && grep -qF "$GITIGNORE_MARKER" "$ROOT/.gitignore" 2>/dev/null; then
  SKIPPED+=(".gitignore (HermesCoder block already present)")
else
  if [ -f "$TPL_DIR/gitignore.append.tpl" ]; then
    printf "\n" >> "$ROOT/.gitignore"
    cat "$TPL_DIR/gitignore.append.tpl" >> "$ROOT/.gitignore"
    CREATED+=(".gitignore (appended HermesCoder block)")
  fi
fi

# --- Report ---
echo
echo "== Summary =="
if [ "${#CREATED[@]}" -gt 0 ]; then
  echo "Created:"
  printf "  - %s\n" "${CREATED[@]}"
fi
if [ "${#SKIPPED[@]}" -gt 0 ]; then
  echo "Skipped:"
  printf "  - %s\n" "${SKIPPED[@]}"
fi

echo
echo "Workstation level: 2 (working) — isolated branch + checks available."
echo "Approval channel: agent-chat (change in .hermes/config.yaml)"
echo
echo "Next: ask your agent to use HermesCoder for the next task."
echo "Status: INITIALIZED"

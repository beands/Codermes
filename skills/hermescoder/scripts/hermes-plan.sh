#!/usr/bin/env bash
# hermes-plan.sh — build a plan-only supervisor prompt and save the plan draft.
#
# Usage:
#   hermes-plan.sh "<task description>" [--slug <slug>]
#
# Reads templates/hermes-supervisor-prompt.template.md, wraps it into a plan_only
# instruction, and writes a plan draft skeleton to .hermes/plans/<YYYYMMDD>-<slug>.md.
# The agent then fills the plan; no files outside .hermes/plans/ are edited.
set -euo pipefail

ROOT="$(pwd)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILL_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TPL="$SKILL_DIR/templates/hermes-supervisor-prompt.template.md"
PLANS_DIR="$ROOT/.hermes/plans"
TODAY="$(date -u +%Y%m%d)"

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

TASK=""
SLUG=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --slug) SLUG="$2"; shift 2 ;;
    --slug=*) SLUG="${1#*=}"; shift ;;
    -h|--help)
      cat <<EOF
Usage: hermes-plan.sh "<task description>" [--slug <slug>]

Generates a plan-only prompt + draft file at .hermes/plans/<YYYYMMDD>-<slug>.md.
No edits to project files. Execution mode forced to plan_only.
EOF
      exit 0 ;;
    *) TASK="$1"; shift ;;
  esac
done

[ -n "$TASK" ] || die "task description required (pass as first argument)"
[ -f "$TPL" ] || die "supervisor template not found: $TPL"

# Slug from task if not provided.
if [ -z "$SLUG" ]; then
  SLUG="$($PY -c 'import re,sys; print(re.sub(r"[^a-z0-9]+","-",sys.argv[1].lower()).strip("-")[:50])' "$TASK" 2>/dev/null || echo "task")"
fi

mkdir -p "$PLANS_DIR"
PLAN_FILE="$PLANS_DIR/$TODAY-$SLUG.md"

SUPERVISOR="$(cat "$TPL")"

cat > "$PLAN_FILE" <<EOF
# Plan draft: $SLUG

- Request ID: \`R1\`
- Date: $TODAY
- Execution mode: \`plan_only\`  (нет правок файлов проекта; только план)
- Task: $TASK

---

## Supervisor prompt (план-режим)

$SUPERVISOR

---

## Инструкция агенту

Ты работаешь в режиме \`plan_only\`. Запрещено редактировать файлы проекта.
Сделай:

1. Intake: кратко переформулируй задачу, определи repo/branch/risks.
2. Workstation gate: проверь git repo, branch, remotes.
3. Repo discovery + context scan (read-only).
4. Plan mode: создай Plan A/B/C/D, каждый шаг с \`Output\` и \`Test\`.
5. Выбери один план и обоснуй.
6. Model routing: распредели шаги по capabilities (см. capability-mapping.yaml).
7. Rollback plan.

Не делай правок. Не коммить. Не пушь. Верни план в формате ниже.

## Структура ответа (заполни)

### Context scan
- Stack:
- Rules read:
- Memory read:
- Existing checks:
- Initial git status:
- Workstation level:

### Plan A — Safe incremental
| Step | Owner (capability) | Mode | Output | Test | Risk |
|---|---|---|---|---|---|

### Plan B — Parallel multi-agent
| Step | Owner (capability) | Worktree | Output | Test | Merge notes |
|---|---|---|---|---|---|

### Plan C — Minimal patch
| Step | Owner (capability) | Mode | Output | Test | Risk |
|---|---|---|---|---|---|

### Plan D — Security-first
| Step | Owner (capability) | Mode | Output | Test | Risk |
|---|---|---|---|---|---|

### Selected plan
- Selected:
- Reason:
- Rollback:
EOF

echo "== HermesCoder plan draft =="
echo "Task: $TASK"
echo "Slug: $SLUG"
echo "Plan file: $PLAN_FILE"
echo
echo "Hand the supervisor prompt above to your agent, or point it at:"
echo "  $PLAN_FILE"
echo "Execution mode: plan_only (no project edits)."
echo "Status: PLAN_DRAFT_READY"

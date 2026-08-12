# 03 — Task Lifecycle

## State machine

```yaml
states:
  intake:
    next: workstation_gate
  workstation_gate:
    pass: memory_state_load
    fail: report_blocker
  memory_state_load:
    next: repo_discovery
  repo_discovery:
    next: context_scan
  context_scan:
    next: plan_mode
  plan_mode:
    next: plan_selection
  plan_selection:
    next: model_routing
  model_routing:
    next: implementation
  implementation:
    next: step_verification
  step_verification:
    pass: next_step_or_full_checks
    fail: fix_loop
  fix_loop:
    next: step_verification
  full_checks:
    pass: security_checks
    fail: fix_loop
  security_checks:
    pass: telegram_report
    fail: fix_or_report_blocker
  telegram_report:
    next: wait_for_approval
  wait_for_approval:
    approve: git_publish
    reject: revise_or_stop
  git_publish:
    next: final_report
  final_report:
    terminal: true
```

## Step 1 — Intake

Collect:

- request id;
- task title;
- target repository path/name;
- expected result;
- constraints;
- risk level;
- deadline if provided;
- whether task can be split;
- approval mode: `plan_only`, `auto_execute_selected_plan`, `step_by_step`.

If repo is unclear, infer from current workdir or known local Git clones. Do not block unless impossible.

## Step 2 — Workstation gate

Use `00-workstation-gate.md`.

## Step 3 — Memory + state

Use `02-memory-and-state.md`.

## Step 4 — Repo discovery

Run deterministic commands:

```bash
git status --short
git branch --show-current
git remote -v
git rev-parse --show-toplevel
find . -maxdepth 3 -type f \( -name 'AGENTS.md' -o -name 'README.md' -o -name 'package.json' -o -name 'pyproject.toml' -o -name 'go.mod' -o -name 'composer.json' -o -name 'pubspec.yaml' \)
```

Record:

- stack;
- repo type;
- protected branches;
- changed/untracked files before task;
- available test/build commands.

## Step 5 — Context scan

No edits.

Recommended delegation:

- Kimi Explore: architecture map, related files, tests.
- Cheap API model: summarize docs/issues.
- Hermes Supervisor: merge findings.

## Step 6 — Plan mode

Use `04-plan-mode.md`.

## Step 7 — Routing

Use `05-model-routing.md` and `templates/model-routing.matrix.yaml`.

## Step 8 — Implementation

Implement one selected plan step at a time.

Rules:

- no unrelated refactor;
- no formatting-only mass changes unless requested;
- one logical change per commit candidate;
- after every step: `git diff --stat`, targeted check, state update.

## Step 9 — Verification

Use `07-verification.md`.

## Step 10 — Security checks

Use `08-security-and-agentic-audit.md`.

## Step 11 — Telegram report

Use `10-telegram-reporting.md`.

## Step 12 — Approval gate

Do not push until explicit approval command is received.

## Step 13 — Git delivery

Use `09-git-delivery-flow.md`.

## Step 14 — Final report

Return:

- branch;
- commits;
- changed files;
- checks;
- security status;
- manual review notes.

## Journal на каждом шаге

Каждый шаг state machine выше должен дополнительно записывать событие в task journal (`.hermes/history/`, см. `references/13-task-journal-and-resume.md`). Journal — основа для resume-after-restart и rollback. Используй `scripts/task-journal.sh` (или `.ps1`) с `append`.

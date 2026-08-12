# Scripts

Scripts are optional helpers. Markdown references remain the source of truth.

Allowed scripts:

- `detect-project.sh` — safe project/stack discovery.
- `quick-security-check.sh` — non-destructive secret/security scan.
- `pre-push-guard.sh` — blocks push when obvious sensitive data is staged.
- `hermes-init.sh` / `hermes-init.ps1` — initialize a local Git project for HermesCoder (AGENTS.md, `.hermes/`, `.gitignore`).
- `hermes-plan.sh` / `hermes-plan.ps1` — build a plan-only supervisor prompt and save the plan draft.
- `task-journal.sh` / `task-journal.ps1` — append/query task journal entries (`.hermes/history/`).
- `rollback-task.sh` / `rollback-task.ps1` — dry-run or apply a rollback of a task's commits (uses journal).

`init/` содержит шаблоны для `hermes-init` (`AGENTS.md.tpl`, `project-config.yaml.tpl`, `gitignore.append.tpl`).

Rules:

- No destructive scripts.
- No deploy scripts.
- No migration scripts.
- Scripts must be readable and auditable.

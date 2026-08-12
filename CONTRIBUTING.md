# Contributing

Contributions should keep HermesCoder agent-neutral and Git-remote-neutral.

## Rules

- Keep the public slug `hermescoder`.
- Do not reintroduce Gitea-specific identity as the project name.
- Keep Gitea only as one supported Git remote.
- Every reference file must support the task lifecycle, model routing, verification, security or delivery workflow.
- Every new template must have a clear usage point in `SKILL.md` or a reference file.
- Run `bash verify.sh` before proposing changes.
- Do not add local caches, generated temporary files, credentials or unrelated source archives.

## Single source of truth

- Push approval commands, protected branches and approval channels live **only** in `skills/hermescoder/config/approval.yaml`. Do not inline these lists elsewhere — reference the config.
- Model routing capabilities live **only** in `skills/hermescoder/templates/capability-mapping.yaml`. When adding a task class, add it to `task_class_to_capability` and ensure the capability exists in `capabilities`.
- Routing is capability-based (supervisor, explorer, coder, complex_coder, cheap_api, strong_reviewer, shell), not tied to a specific CLI name. Concrete agent names are defaults, overridable via `agents.*`.

## New features

- Task journal (`.hermes/history/`) is append-only. Never overwrite or delete journal lines.
- New scripts must have a bash (`.sh`) and PowerShell (`.ps1`) variant, and bash scripts must start with `set -euo pipefail`.
- New references must be added to the mandatory load order in `skills/hermescoder/SKILL.md`.
- When adding a regression scenario, place it under `tests/fixtures/` and ensure `python3 tests/run-scenarios.py` passes.

## Validation

Before proposing changes run:

```bash
python3 scripts/validate-templates.py
python3 tests/run-scenarios.py
bash verify.sh
```

After changing skill files, rebuild the distribution archive with `bash scripts/build-dist.sh` (or `.ps1`) so `dist/`, `dist/SHA256SUMS` and `manifest.json` stay synchronized.

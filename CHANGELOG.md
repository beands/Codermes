# Changelog

## 2.2.0 - 2026-08-12

### Single source of truth
- Added `skills/hermescoder/config/approval.yaml`: push approval commands, invalid examples, identity rules, protected branches, branch naming, approval channels.
- SKILL.md, references 09/10, project-bootstrap/AGENTS.md, model-routing.matrix.yaml, telegram-status.template and README now point at the config instead of inlining command lists.

### Capability-based model routing
- Added `skills/hermescoder/templates/capability-mapping.yaml`: routing is built on capabilities (supervisor, explorer, coder, complex_coder, cheap_api, strong_reviewer, shell) instead of hardcoded CLI names.
- References 05/11, supervisor prompt and docs/model-routing.md rewritten on capability terminology; defaults keep Kimi+Codex environment working unchanged.
- `agent-assignment.schema.json` `owner` now accepts capability ids as well as concrete agent names.

### Approval channel abstraction
- Telegram is no longer the only approval channel. Supported channels: `agent-chat` (default), `telegram`, `ide-prompt`, `file-signal`. Active channel selected in project `.hermes/config.yaml`.

### New features
- `hermes init` (`scripts/hermes-init.{sh,ps1}` + `scripts/init/` templates): initializes a Git project with AGENTS.md, `.hermes/{state,history,plans}/`, `.hermes/config.yaml`, appends HermesCoder block to `.gitignore`, detects stack and fills commands.
- Task journal + resume: `templates/task-journal-entry.schema.json`, `scripts/task-journal.{sh,ps1}` (append/last/list/show/resume), `references/13-task-journal-and-resume.md`. Append-only audit trail in `.hermes/history/` for resume-after-restart and rollback.
- `hermes plan` (`scripts/hermes-plan.{sh,ps1}`): builds a plan-only supervisor prompt and saves a plan draft; `references/04-plan-mode.md` documents it as the recommended entry point.
- Rollback automation: `scripts/rollback-task.{sh,ps1}` + `references/14-rollback.md`. Dry-run by default; `--apply` runs `git revert`; `--apply --reset` runs `git reset --hard` with confirmation. Never force-pushes; records a `rollback` journal event.

### Quality and testing
- `scripts/validate-templates.py`: validates JSON schemas (meta-schema + sample instance), YAML structural keys, capability-mapping consistency, approval.yaml consistency, SKILL.md cross-references and script strict mode.
- `tests/fixtures/` (simple-bug, auth-feature, multi-agent) + `tests/run-scenarios.py`: regression scenarios asserting fixtures align with capability-mapping and the assignment schema.
- `verify.sh` extended: checks new refs (13, 14), new templates (capability-mapping.yaml, task-journal-entry.schema.json), `config/`, all new scripts + PowerShell ports, and runs `validate-templates.py`.
- `.github/workflows/validate.yml`: split into `validate`, `templates` and `scenarios` jobs; installs jsonschema + pyyaml.

## 2.1.0 - 2026-06-30

- Rebranded the public package as HermesCoder.
- Kept Hermes Project Flow as the internal workflow name.
- Removed Gitea-specific identity from the public project name.
- Treated Gitea as one supported Git remote, not the core product.
- Added workstation gate, plan mode, model routing, verification and security workflow references.
- Added agent loading guidance for Hermes, Codex CLI, Kimi Code, Cursor, Claude Code, OpenCode, Devin, Kiro and generic AI agents.
- Added local install, PowerShell install, verification script, release archive and checksum workflow.

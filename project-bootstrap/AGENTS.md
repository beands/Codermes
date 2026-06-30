# AGENTS.md

This repository is managed by Hermes Agent with the global `hermescoder` skill.

## Project

Briefly describe:

- product purpose;
- main users;
- key scenarios;
- tech stack;
- external services.

## Commands

Fill these for the project:

- Install: `...`
- Dev: `...`
- Test: `...`
- Lint: `...`
- Typecheck: `...`
- Build: `...`

## Structure

- `src/` — main code
- `docs/` — documentation
- `tests/` — tests
- `scripts/` — safe helper scripts
- `.hermes/state/` — local non-committed task state

## Mandatory Hermes workflow

For every assigned task:

1. Read this file first.
2. Run workstation gate.
3. Read `~/code/memory.md` if it exists.
4. Do not edit before plan mode.
5. Create multiple plans for non-trivial tasks:
   - Plan A: safe incremental
   - Plan B: parallel multi-agent
   - Plan C: minimal patch
   - Plan D: security-first
6. Select one plan and record why.
7. Route subtasks between Shell, Kimi Code, Codex/OpenAI and API models.
8. Implement only selected plan items.
9. Verify every plan item.
10. Run available checks.
11. Run secret/security checks before report.
12. Report result to Telegram/agent chat.
13. Wait for explicit approval before pushing to the configured Git remote.
14. Push only to a new date-prefixed branch.

## Branching

Local work branch:

```text
work/<YYYYMMDD>-<task-slug>
```

Final Git branch after approval:

```text
<type>/<YYYYMMDD>-<task-slug>
```

Never push directly to:

- `main`
- `master`
- `develop`
- `production`
- `release/*`

## Forbidden without explicit approval

- deleting files/directories;
- database migrations;
- production config changes;
- deploy;
- force push;
- changing domains, payments, access rights;
- adding new external services;
- modifying secrets;
- broad agent permissions;
- memory/routing/tool changes.

## Secrets

Do not read, print or commit:

- `.env*`
- private keys
- API tokens
- database dumps
- production credentials
- user personal data

## Checks

Before final report, run available checks:

```bash
git diff --check
git status --short
```

Also run project-specific commands if present:

- Node.js: `npm run lint`, `npm run typecheck`, `npm test`, `npm run build`
- Python: `pytest`, `ruff check .`
- Flutter: `flutter analyze`, `flutter test`, `flutter build apk --debug`

## Verification evidence

- Code: test/lint/build output.
- UI: screenshots of changed screens.
- API: actual request/response.
- Docs: rendered/validated markdown and diff.
- Security: quick security check.

## Push approval

Valid approval commands:

- `загружай`
- `можно пушить`
- `approve push`
- `push to git`
- `отправить в git`
- `публикуй ветку`

Short answers like `ок`, `да`, `норм` are not push approval.

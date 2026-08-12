# 09 — Local Git Delivery Flow

## Purpose

Publish completed and verified changes to the configured Git remote only after explicit approval.

## Branch policy

Защищённые ветки берутся из `config/approval.yaml` → `protected_branches`. По умолчанию never push directly to: `main`, `master`, `develop`, `production`, `release/*`.

## Branch naming

After approval, create a new branch:

```text
<type>/<YYYYMMDD>-<task-slug>
```

Examples:

```text
feature/20260630-add-skills-module
fix/20260630-auth-session-crash
refactor/20260630-agent-routing
docs/20260630-update-hermes-skill
```

## Local work before approval

Before push approval, use a local-only branch:

```text
work/<YYYYMMDD>-<task-slug>
```

This branch may contain uncommitted or draft work. Do not push it.

## Publish after approval

После явного approval через настроенный approval channel:

```bash
git status --short
git diff --check
git switch -c <type>/<YYYYMMDD>-<task-slug>
git add <intentional files only>
git commit -m "<type>: <short task summary>"
git push -u origin <type>/<YYYYMMDD>-<task-slug>
```

If local work branch already exists and is suitable:

```bash
git branch -m <type>/<YYYYMMDD>-<task-slug>
git push -u origin <type>/<YYYYMMDD>-<task-slug>
```

## Commit rules

- small logical commits;
- imperative message;
- no secrets;
- no unrelated formatting;
- include tests/docs commit when separate enough.

Recommended sequence:

```text
feat: add backend endpoint
feat: add frontend screen
test: cover new endpoint
docs: update agent notes
chore: update routing config
```

## Pre-push guard

Before push:

```bash
scripts/pre-push-guard.sh || exit 1
```

Or manually:

```bash
git status --short
git diff --cached --check
git diff --cached --name-only
git diff --cached | grep -Ei 'api[_-]?key|secret|token|password|BEGIN .*PRIVATE KEY|sk-[A-Za-z0-9]' && exit 1 || true
```

## Final report

After push, report:

- branch name;
- remote URL if available;
- commit list;
- changed files;
- checks;
- known risks;
- next manual actions.

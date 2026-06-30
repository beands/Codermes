# 01 — Global Rules

## Purpose

Mandatory rules for every Hermes task executed inside a local Git project.

## Operating principles

1. Plan before edits.
2. Use the cheapest capable model for each subtask.
3. Use deterministic CLI commands for facts.
4. Keep strong/high-context models for architecture, risky code and final review.
5. Do not push before Telegram/user approval.
6. Do not change production branches directly.
7. Keep git history clean and readable.
8. Make changes reversible.
9. Verify every plan item.
10. Report honestly: done, failed, skipped, blocked.

## Context priority

Read context in this order:

1. Current user task.
2. `AGENTS.md` / `CLAUDE.md` / `.cursorrules` / project rules.
3. `~/code/memory.md` if it exists.
4. README and project docs.
5. Existing task/issue files.
6. Framework config and package files.
7. Current git status/diff.
8. Relevant source and tests.

## Safety rules

- Do not read or print `.env`, private keys, tokens, database dumps or credentials.
- Do not commit secrets, dumps, user uploads, generated heavy files, personal data or private keys.
- Do not run destructive commands without explicit approval.
- Do not delete files, migrations, uploads or directories without approval.
- Do not install dependencies unless required and justified in plan.
- Do not change architecture silently.
- Do not bypass tests to claim success.
- Do not convert a small task into unrelated refactoring.
- Do not use external network services unless the task explicitly needs them and access is approved.

## Definition of Done

A task is done only if:

- requirements are implemented;
- selected plan was followed or deviation is documented;
- no unintended files are changed;
- every plan item is checked;
- checks were run or absence is explained;
- failures are fixed or clearly reported;
- security/secret checks were considered;
- branch is ready for review;
- Telegram/user received a report with evidence.

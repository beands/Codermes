# 04 — Plan Mode

## Purpose

Plan mode prevents blind edits and forces clear task decomposition before implementation.

Based on local `planning.md`.

## When to plan

Create a plan when the request includes:

- multiple files or components;
- dependencies between parts;
- UI changes needing visual verification;
- words like "build", "create", "implement", "fix", "refactor";
- database/API/auth/security changes;
- any task that will be pushed to a configured Git remote.

Do not create a heavy plan for one-line answers or simple code questions.

## `hermes plan` — recommended entry point

Для оценки задачи перед реализацией используй `scripts/hermes-plan.sh` (или `.ps1`):

```bash
scripts/hermes-plan.sh "add login page with email and google oauth" --slug add-login-page
```

Скрипт создаёт черновик плана в `.hermes/plans/<YYYYMMDD>-<slug>.md` с готовым supervisor-prompt в режиме `plan_only` (без правок файлов проекта). Это first-class способ «посмотреть план, потом решить» — удобно перед дорогими задачами и для ревью подхода с пользователем.

## Planning rules

- Do not edit files during planning.
- Inspect repo and relevant context first.
- For non-trivial tasks, produce 2-4 plan variants.
- Select one plan explicitly.
- Record model routing and verification commands.
- Every step must have `Output` and `Test`.

## Required step format

```markdown
Step N: <what>
- Owner: <model/cli>
- Mode: <read-only|write|review|command>
- Output: <file/endpoint/screen/test/diff that exists after>
- Test: <command/manual check/evidence>
- Risk: <low|medium|high>
```

## Plan variants

### Plan A — Safe incremental

Use when:

- project is unfamiliar;
- task touches auth/payment/security/database;
- risk is high;
- user needs reliability over speed.

Characteristics:

- small sequential steps;
- targeted checks after each phase;
- minimal conflicts;
- safest default.

### Plan B — Parallel multi-agent

Use when:

- task has independent parts;
- backend/frontend/docs/tests can be separated;
- time matters;
- repo supports worktrees or isolated branches.

Characteristics:

- separate worktrees;
- separate agents;
- integration by Hermes Supervisor or Codex;
- stronger merge coordination.

### Plan C — Minimal patch

Use when:

- bug is isolated;
- user wants quick fix;
- small diff is preferred.

Characteristics:

- smallest change;
- limited scope;
- quick verification.

### Plan D — Security-first

Use when:

- task touches auth, payments, tokens, roles, permissions, uploads, AI-agent tools, memory or external content;
- dependencies are changed;
- agentic workflow is modified.

Characteristics:

- threat scan first;
- implementation second;
- strong model review;
- security evidence required.

## Selection rule

Default selection:

- low risk, isolated bug: Plan C;
- normal feature: Plan A;
- independent multi-part feature: Plan B;
- auth/security/agentic risk: Plan D or Plan A + D checks.

## Bad plan examples

Avoid:

- "Implement the thing"
- no test command;
- vague "update UI";
- no file/output;
- no rollback plan;
- one huge step covering all changes.

## Rollback plan

Every selected plan must include:

- `git restore <files>` or branch reset approach;
- dependency rollback if packages changed;
- database rollback or "manual approval required";
- how to revert commits after push if needed.

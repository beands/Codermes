# 05 — Model Routing

## Goal

Reduce token spend and improve quality by assigning each subtask to the cheapest capable model/CLI.

## Routing principle

Use the **cheapest capable model** by default. Escalate only when:

- risk is high;
- checks fail twice;
- auth/payment/security/database is involved;
- architecture changes;
- more than 20 files are touched;
- user explicitly asks for deep review.

## Roles

### Hermes Supervisor

Use for:

- intake;
- state tracking;
- plan selection;
- routing;
- conflict resolution;
- approval gate;
- Telegram reports;
- final decision.

Do not use Supervisor for large code edits unless no other agent is available.

### Shell / deterministic CLI

Use for facts and checks:

- `git`;
- `rg` / `grep`;
- `find`;
- package manager commands;
- lint/test/build;
- static checks.

Do not ask a model to guess facts that shell can return.

### Kimi Code Explore

Use for:

- read-only repo map;
- dependency discovery;
- file search;
- architecture summary;
- locating tests;
- finding similar implementations.

Default mode: `read-only`.

### Kimi Code Coder

Use for:

- low/medium-risk code edits;
- UI polish;
- docs;
- tests generation;
- repetitive updates;
- simple bug fixes;
- markdown/json/yaml transforms if cheap API model is unavailable.

### Codex / OpenAI CLI

Use for:

- complex feature implementation;
- backend/API logic;
- refactoring;
- failing tests repair;
- integration work;
- PR-style diff review;
- worktree-based batch fixing.

### Cheap API model

Use for:

- summaries;
- markdown;
- JSON/YAML;
- changelogs;
- routing table formatting;
- Telegram report drafts;
- repetitive text/data transformations.

### Strong API model

Use for:

- architecture review;
- security review;
- auth/payment/database risk;
- final high-risk diff review;
- agentic security review;
- model-routing decision when risk is unclear.

## Task classes

| Task class | Primary | Fallback | Reviewer |
|---|---|---|---|
| Repo exploration | Kimi Explore | Shell | Hermes |
| Docs/skills/prompts | Cheap API | Kimi Coder | Hermes |
| Simple UI/frontend | Kimi Coder | Codex | Hermes |
| Complex frontend state | Codex | Kimi Coder | Hermes/Strong |
| Backend feature | Codex | Kimi Coder | Strong |
| Auth/security/payment | Codex | Strong API | Strong |
| Database migration | Codex | Strong API | Strong |
| Tests generation | Kimi Coder | Codex | Hermes |
| Failing tests | Codex | Strong API | Hermes |
| Large refactor | Codex | Kimi Coder | Strong |
| Security audit | Shell + Strong API | Codex | Hermes |
| Final report | Cheap API | Hermes | Hermes |
| Final review | Strong API | Codex | Hermes |

## Multi-agent assignment rules

- Split by independent ownership: backend, frontend, tests, docs, security.
- Avoid two write agents editing the same file simultaneously.
- For parallel work, use git worktrees:
  - `worktrees/<task-id>-backend`
  - `worktrees/<task-id>-frontend`
  - `worktrees/<task-id>-tests`
- Hermes Supervisor integrates final diff.
- Codex handles merge conflicts or complex integration.
- Strong API reviews high-risk final diff.

## Token budget rules

1. Shell facts first.
2. Kimi Explore for broad read-only scan.
3. Cheap API for text/data formatting.
4. Kimi Coder for simple implementation.
5. Codex for complex implementation.
6. Strong API only for architecture/security/final high-risk review.

## Escalation triggers

Escalate to Codex or Strong API when:

- test fails twice;
- task touches auth, payments, permissions, tokens, uploads, DB schema;
- task changes agent permissions, memory, tool routing, Telegram commands or Git delivery flow;
- model proposes unsafe command;
- diff becomes unexpectedly large;
- requirements conflict.

## Required routing output

Every selected plan must produce assignment JSON matching `templates/agent-assignment.schema.json`.

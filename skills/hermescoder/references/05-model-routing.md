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

## Capability-based routing

HermesCoder маршрутизирует от **capability** (роли), а не от захардкоженного имени CLI. Это делает skill agent-neutral: одна и та же логика работает с Kimi Code, Codex, Claude Code, Cursor, Gemini, локальными Ollama-моделями или связкой.

Сопоставление:

1. **task class → capability** — таблица ниже (`task_class_to_capability`).
2. **capability → конкретный agent** — берётся из `templates/capability-mapping.yaml` (`capabilities.<name>.default` + `fallback`).
3. **пользователь переопределяет** `agents.*` в локальной копии mapping-файла под свою среду.

Canonical mapping — `templates/capability-mapping.yaml`. Не дублируйте defaults в планах: ссылайтесь на capability. Конкретные имена ниже — это defaults «из коробки» для среды Kimi + Codex.

## Roles (capabilities)

### supervisor
- default: `hermes-supervisor`
- Use for: intake, state tracking, plan selection, routing, conflict resolution, approval gate, status reports, final decision.
- Do not use Supervisor for large code edits unless no other agent is available.

### explorer
- default: `kimi-explore`, fallback: `shell-cli`
- mode: `read-only`
- Use for: read-only repo map, dependency discovery, file search, architecture summary, locating tests, finding similar implementations.

### coder
- default: `kimi-coder`, fallback: `codex`
- mode: `write`
- Use for: low/medium-risk code edits, UI polish, docs, tests generation, repetitive updates, simple bug fixes, markdown/json/yaml transforms if cheap API model is unavailable.

### complex_coder
- default: `codex`, fallback: `kimi-coder`
- modes: `write`, `fix-loop`, `worktree`
- Use for: complex feature implementation, backend/API logic, refactoring, failing tests repair, integration work, PR-style diff review, worktree-based batch fixing.

### cheap_api
- default: `cheap-api-model`, fallback: `kimi-coder`
- mode: `write`
- Use for: summaries, markdown, JSON/YAML, changelogs, routing table formatting, status report drafts, repetitive text/data transformations.

### strong_reviewer
- default: `strong-api-model`, fallback: `codex`
- mode: `review-only`
- Use for: architecture review, security review, auth/payment/database risk, final high-risk diff review, agentic security review, model-routing decision when risk is unclear.

### shell
- default: `shell-cli`
- mode: `command`
- Use for facts and checks: `git`, `rg`/`grep`, `find`, package manager commands, lint/test/build, static checks.
- Do not ask a model to guess facts that shell can return.

## Task classes

Mapping `task class → primary capability` (full map — `templates/capability-mapping.yaml` → `task_class_to_capability`). Ниже primary/fallback/reviewer показаны как defaults среды Kimi + Codex.

| Task class | Primary (capability) | Fallback | Reviewer |
|---|---|---|---|
| Repo exploration | explorer (Kimi Explore) | Shell | supervisor |
| Docs/skills/prompts | cheap_api (Cheap API) | coder (Kimi Coder) | supervisor |
| Simple UI/frontend | coder (Kimi Coder) | complex_coder (Codex) | supervisor |
| Complex frontend state | complex_coder (Codex) | coder (Kimi Coder) | strong_reviewer |
| Backend feature | complex_coder (Codex) | coder (Kimi Coder) | strong_reviewer |
| Auth/security/payment | complex_coder (Codex) | strong_reviewer (Strong API) | strong_reviewer |
| Database migration | complex_coder (Codex) | strong_reviewer (Strong API) | strong_reviewer |
| Tests generation | coder (Kimi Coder) | complex_coder (Codex) | supervisor |
| Failing tests | complex_coder (Codex) | strong_reviewer (Strong API) | supervisor |
| Large refactor | complex_coder (Codex) | coder (Kimi Coder) | strong_reviewer |
| Security audit | shell (Shell) + strong_reviewer | complex_coder (Codex) | supervisor |
| Agentic security review | strong_reviewer (Strong API) | complex_coder (Codex) | supervisor |
| Status / final report | cheap_api (Cheap API) | supervisor | supervisor |
| Final review | strong_reviewer (Strong API) | complex_coder (Codex) | supervisor |

## Multi-agent assignment rules

- Split by independent ownership: backend, frontend, tests, docs, security.
- Avoid two write agents editing the same file simultaneously.
- For parallel work, use git worktrees:
  - `worktrees/<task-id>-backend`
  - `worktrees/<task-id>-frontend`
  - `worktrees/<task-id>-tests`
- Supervisor integrates final diff.
- complex_coder handles merge conflicts or complex integration.
- strong_reviewer reviews high-risk final diff.

## Token budget rules

1. Shell facts first.
2. explorer for broad read-only scan.
3. cheap_api for text/data formatting.
4. coder for simple implementation.
5. complex_coder for complex implementation.
6. strong_reviewer only for architecture/security/final high-risk review.

## Escalation triggers

Escalate to complex_coder or strong_reviewer when:

- test fails twice;
- task touches auth, payments, permissions, tokens, uploads, DB schema;
- task changes agent permissions, memory, tool routing, approval commands or Git delivery flow;
- model proposes unsafe command;
- diff becomes unexpectedly large;
- requirements conflict.

Full list — `templates/capability-mapping.yaml` → `escalate_when`.

## Required routing output

Every selected plan must produce assignment JSON matching `templates/agent-assignment.schema.json`. В assignment используй `owner` = capability или конкретный agent из mapping; не захардкоденный CLI.

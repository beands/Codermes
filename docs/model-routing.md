# Маршрутизация моделей

HermesCoder использует принцип cheapest capable model: сначала выбирается самый дешевый инструмент, который достаточно надежен для подзадачи. Эскалация к сильной модели выполняется только при риске или сложности.

## Capability-based routing

Маршрутизация строится от **capability** (роли), а не от захардкоженного имени CLI. Это делает skill agent-neutral: Kimi Code, Codex, Claude Code, Cursor, Gemini, локальные Ollama-модели — все работают через одну логику.

Сопоставление:
1. task class → capability (`task_class_to_capability`)
2. capability → конкретный agent (`capabilities.<name>.default` + `fallback`)
3. пользователь переопределяет `agents.*` под свою среду

## Роли (capabilities) и defaults

- supervisor (default: Hermes Supervisor) — жизненный цикл задачи, выбор плана, отчеты и approval gates.
- shell (default: Shell/CLI) — факты Git, tests, lint, build, архивы и checksum.
- explorer (default: Kimi Explore) — read-only анализ репозитория.
- coder (default: Kimi Coder) — простые и средние правки.
- complex_coder (default: Codex/OpenAI CLI) — сложный код, backend, refactor, failing tests и integration.
- cheap_api (default: Cheap API model) — Markdown, JSON, YAML и status reports.
- strong_reviewer (default: Strong API model) — architecture review, security review и high-risk final review.

## Когда повышать уровень модели

Эскалируйте задачу к complex_coder или strong_reviewer, если изменения касаются:

- auth;
- payments;
- permissions;
- secrets;
- database schema;
- agent tools;
- memory;
- approval flow;
- повторно падающих tests.

Исполняемые файлы routing:

```text
skills/hermescoder/templates/capability-mapping.yaml   # canonical: capability → agent
skills/hermescoder/templates/model-routing.matrix.yaml  # task class → routing entry
```

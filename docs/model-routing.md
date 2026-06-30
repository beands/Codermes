# Маршрутизация моделей

HermesCoder использует принцип cheapest capable model: сначала выбирается самый дешевый инструмент, который достаточно надежен для подзадачи. Эскалация к сильной модели выполняется только при риске или сложности.

## Роли

- Hermes Supervisor — жизненный цикл задачи, выбор плана, отчеты и approval gates.
- Shell/CLI — факты Git, tests, lint, build, архивы и checksum.
- Kimi Explore — read-only анализ репозитория.
- Kimi Coder — простые и средние правки.
- Codex/OpenAI CLI — сложный код, backend, refactor, failing tests и integration.
- Cheap API model — Markdown, JSON, YAML и status reports.
- Strong API model — architecture review, security review и high-risk final review.

## Когда повышать уровень модели

Эскалируйте задачу к Codex или strong review model, если изменения касаются:

- auth;
- payments;
- permissions;
- secrets;
- database schema;
- agent tools;
- memory;
- Telegram approval flow;
- повторно падающих tests.

Исполняемая routing matrix находится здесь:

```text
skills/hermescoder/templates/model-routing.matrix.yaml
```

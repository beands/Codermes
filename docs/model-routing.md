# Model Routing

HermesCoder uses the cheapest capable model by default and escalates only when risk or complexity requires it.

## Default Roles

- Hermes Supervisor: task lifecycle, plan selection, reports and approval gates.
- Shell/CLI: Git facts, tests, lint, build, archive and checksum verification.
- Kimi Explore: read-only repository analysis.
- Kimi Coder: simple or medium implementation tasks.
- Codex/OpenAI CLI: complex code, backend work, refactors, failing tests and integration.
- Cheap API model: Markdown, JSON, YAML and status reports.
- Strong API model: architecture review, security review and high-risk final review.

## Escalation

Escalate to Codex or a strong review model when work touches auth, payments, permissions, secrets, database schemas, agent tools, memory, Telegram approval flow, or when tests fail twice.

The executable routing matrix is in:

```text
skills/hermescoder/templates/model-routing.matrix.yaml
```

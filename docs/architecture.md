# Архитектура

HermesCoder — глобальный orchestration-skill, а не один большой prompt. Публичное имя пакета — HermesCoder. Внутренний процесс называется Hermes Project Flow.

## Компоненты

- `SKILL.md` — точка входа, trigger, порядок загрузки references и обязательные правила.
- `references/` — подробные инструкции по этапам workflow.
- `templates/` — шаблоны планов, model routing, verification, security-отчетов и agent assignment.
- `scripts/` — детерминированные локальные проверки.
- `project-bootstrap/AGENTS.md` — правила, которые копируются в конкретный локальный Git-проект.

## Почему не один prompt

Один большой prompt быстро устаревает, перегружает контекст и плохо масштабируется между агентами. HermesCoder использует progressive disclosure:

1. агент сначала читает `SKILL.md`;
2. затем загружает reference-файлы в обязательном порядке;
3. templates и scripts используются только тогда, когда нужны.

Так skill остается понятным для Codex, Kimi Code, Hermes, Cursor, Claude Code и других агентов.

## Нейтральность к Git remote

HermesCoder работает с локальным Git-репозиторием и его настроенным remote. GitHub, GitLab, Gitea, Forgejo и bare Git server — это варианты доставки, а не identity проекта.

# Загрузка в агентов и CLI

HermesCoder можно загрузить в любой AI-агент или CLI, который умеет читать локальные файлы.

## Важное правило языка

После загрузки HermesCoder агент должен общаться с пользователем на русском языке по умолчанию. Исключения: команды, код, пути, API-поля, логи и ошибки инструментов.

## Hermes

Установите skill в:

```text
~/.hermes/skills/beandsmedia/hermescoder/
```

Загрузите `SKILL.md`, затем reference-файлы в обязательном порядке.

## Codex CLI

Скопируйте `skills/hermescoder` в директорию skills для Codex или явно передайте путь:

```text
~/.hermes/skills/beandsmedia/hermescoder/SKILL.md
```

Запускайте skill `hermescoder` для coding-задач в локальных Git-проектах.

## Kimi Code

Сначала используйте Kimi Code в read-only режиме для исследования. Перед реализацией загрузите `SKILL.md` и references от `00-workstation-gate.md` до `12-local-skills-compatibility.md`.

## Cursor

Скопируйте `project-bootstrap/AGENTS.md` в проект и укажите путь к глобальному skill в правилах агента.

## Claude Code

Скопируйте `skills/hermescoder` в директорию skills Claude Code или явно укажите путь к установленному `SKILL.md`.

## OpenCode, Devin, Kiro и другие агенты

Используйте общий протокол:

1. Прочитать `SKILL.md`.
2. Загрузить references в обязательном порядке.
3. Использовать templates для plan, routing, verification, security и report.
4. Не редактировать файлы до plan mode.
5. Общаться с пользователем на русском языке.
6. Не делать push без явного approval.

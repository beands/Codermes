---
name: hermescoder
description: Бесплатный глобальный workflow для AI-разработки в локальных Git-репозиториях. Используй, когда Hermes, Codex CLI, Kimi Code, Cursor, Claude Code, OpenCode, Devin, Kiro или другой агент должен на русском языке спланировать, распределить между моделями, реализовать, проверить, отчитаться и при явном разрешении опубликовать coding-задачу через Git.
---

# HermesCoder

Используй этот skill, когда пользователь поручает задачу, которую нужно спланировать, реализовать, проверить и, при явном разрешении, отправить из локального Git-проекта в настроенный remote.

HermesCoder — публичный глобальный skill. Внутренний workflow называется Hermes Project Flow. Этот skill не заменяет специализированные skills; он координирует их и заставляет CLI-модели, API-модели и shell-инструменты работать по одному жизненному циклу.

## Язык работы

- Общайся с пользователем на русском языке по умолчанию.
- Пиши планы, отчеты, риски, вопросы и финальные сообщения на русском.
- Оставляй команды, пути, имена файлов, API-поля, названия моделей и текст ошибок инструментов в исходном виде.
- Переключайся на другой язык только если пользователь явно попросил.
- Если локальный `AGENTS.md` задает язык проекта, соблюдай его; если там ничего не сказано, используй русский.

## Поддерживаемые Git remote

Skill не привязан к одному Git-хостингу. Он работает с любым локальным Git-репозиторием и настроенным remote: GitHub, GitLab, Gitea, Forgejo или bare Git server.

## Поддерживаемые агенты

- Hermes Agent
- Codex CLI / OpenAI CLI
- Kimi Code
- Cursor
- Claude Code
- OpenCode
- Devin
- Kiro
- Другие AI-агенты, которые умеют читать `SKILL.md` и связанные reference-файлы

## Обязательный порядок загрузки

Перед любыми правками файлов проекта загрузи references в таком порядке:

1. `references/00-workstation-gate.md`
2. `references/01-global-rules.md`
3. `references/02-memory-and-state.md`
4. `references/03-task-lifecycle.md`
5. `references/04-plan-mode.md`
6. `references/05-model-routing.md`
7. `references/06-execution.md`
8. `references/07-verification.md`
9. `references/08-security-and-agentic-audit.md`
10. `references/09-git-delivery-flow.md`
11. `references/10-telegram-reporting.md`
12. `references/11-cli-adapters.md`
13. `references/12-local-skills-compatibility.md`
14. `references/13-task-journal-and-resume.md`
15. `references/14-rollback.md`

Используй `templates/` для intake, планов, model routing, verification, security-отчетов, Telegram/status-отчетов и agent assignments.

## Основной workflow

```text
ПРИЕМ ЗАДАЧИ
  -> WORKSTATION GATE
  -> MEMORY + STATE LOAD
  -> REPO DISCOVERY
  -> CONTEXT SCAN
  -> PLAN MODE: A/B/C/D
  -> MODEL ROUTING
  -> IMPLEMENTATION
  -> STEP VERIFICATION
  -> FIX LOOP
  -> SECURITY + AGENTIC CHECKS
  -> ОТЧЕТ ЧЕРЕЗ НАСТРОЕННЫЙ APPROVAL CHANNEL
  -> ОЖИДАНИЕ ЯВНОГО РАЗРЕШЕНИЯ
  -> ВЕТКА С ДАТОЙ
  -> СЕРИЯ КОММИТОВ
  -> PUSH В НАСТРОЕННЫЙ GIT REMOTE
  -> ФИНАЛЬНЫЙ ОТЧЕТ
```

## Непереговорные правила

- Не делай push в настроенный Git remote без явного разрешения пользователя через настроенный approval channel (по умолчанию — agent chat; поддерживаются также Telegram, IDE prompt, file-signal).
- Не работай напрямую в `main`, `master`, `develop`, `production` или `release/*`.
- Не используй одну дорогую/high-context модель для всей задачи, кроме маленьких или высокорисковых задач.
- Всегда составляй план перед правками файлов.
- Для нетривиальных задач составляй несколько вариантов плана и выбирай один.
- Каждый шаг плана должен иметь `Output` и `Test`.
- Каждый измененный шаг должен быть проверен.
- Если проверка падает, исправь перед финальным отчетом. Если невозможно — сообщи точный blocker и evidence.
- Не читай, не печатай и не коммить secrets.
- Не меняй persistent memory, если пользователь явно не попросил сохранить предпочтение.
- Не изменяй этот skill во время обычного выполнения проектных задач.

## Главный supervisor prompt

Используй `templates/hermes-supervisor-prompt.template.md` как верхнеуровневый prompt для Hermes или другого supervisor-агента.

## Команды approval

Единый источник правил approval — `config/approval.yaml`. Считай разрешением на push только команды из `push_approval.valid_commands` (например `approve push`, `загружай`, `можно пушить`, `push to git`, `отправить в git`, `публикуй ветку`).

Защищённые ветки (`push_approval` + `protected_branches`), недопустимые ответы (`push_approval.invalid_examples`) и правила проверки identity — тоже берутся из `config/approval.yaml`.

Любой неясный ответ не является approval.

## Критерии завершения

Задача завершена только когда:

- workstation gate пройден или blockers явно описаны;
- у задачи есть state id;
- memory проверена, если доступна;
- план создан;
- выбранный план содержит model routing;
- реализация соответствует плану;
- каждый пункт плана имеет evidence;
- tests, lint, build и security checks запущены или объяснено, почему они недоступны;
- отчет отправлен на русском языке;
- push выполнен только после явного approval;
- финальная Git-ветка имеет date prefix;
- финальный отчет содержит branch name, commits, changed files и risks.

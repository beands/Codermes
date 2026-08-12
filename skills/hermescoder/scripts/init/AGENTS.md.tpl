# AGENTS.md
#
# Этот файл сгенерирован `hermes init`. Заполните секции ниже под ваш проект.
# Skill HermesCoder читает этот файл перед любыми правками.

## Язык проекта

Основной язык общения с пользователем — русский. Переключайся на другой язык только
по явному запросу пользователя. Команды, пути, API-поля и ошибки инструментов
оставляй в исходном виде.

## Проект

- Назначение: <опишите продукт>
- Основные пользователи: <опишите>
- Ключевые сценарии: <опишите>
- Tech stack: __STACK__  <!-- автоматически заполнено hermes init -->
- Внешние сервисы: <опишите>

## Команды

Установленные/определённые команды проекта (заполните при необходимости):

__COMMANDS__

## Структура

- `src/` — основной код
- `docs/` — документация
- `tests/` — тесты
- `scripts/` — безопасные helper-скрипты
- `.hermes/state/` — локальное состояние задач (не для commit)
- `.hermes/history/` — journal задач (не для commit)
- `.hermes/plans/` — локальные планы (не для commit)

## Workflow Hermes

Для каждой задачи:

1. Прочитай этот файл.
2. Выполни workstation gate.
3. Прочитай `~/code/memory.md`, если существует.
4. Не редактируй файлы до plan mode.
5. Для нетривиальных задач создай Plan A/B/C/D и выбери один.
6. Распредели подзадачи по capabilities (см. capability-mapping.yaml).
7. Реализуй только пункты выбранного плана.
8. Проверяй каждый пункт.
9. Перед отчетом — secret/security checks.
10. Отправь отчёт через настроенный approval channel.
11. Жди явного approval перед push.
12. Push — только в новую ветку с date prefix.

## Approval channel

Активный канал: __APPROVAL_CHANNEL__  <!-- agent-chat | telegram | ide-prompt | file-signal -->
Правила и команды — в глобальном `config/approval.yaml`.

## Ветки

Шаблоны и защищённые ветки — в глобальном `config/approval.yaml`.
Никогда не делай push напрямую в main, master, develop, production, release/*.

## Запрещено без явного approval

- удалять файлы или директории;
- выполнять database migrations;
- менять production config;
- делать deploy или force push;
- менять secrets, домены, payments, access rights;
- расширять agent permissions;
- менять memory/routing/tool settings.

## Secrets

Не читай, не печатай и не коммить: `.env*`, private keys, API tokens,
database dumps, production credentials, user personal data.

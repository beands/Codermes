# AGENTS.md

Этот репозиторий обслуживается Hermes Agent с глобальным skill `hermescoder`.

## Язык проекта

Основной язык общения с пользователем — русский.

Агент должен:

- отвечать на русском языке по умолчанию;
- писать планы, отчеты, риски и финальные сообщения на русском;
- оставлять команды, имена файлов, API-поля, логи и ошибки инструментов в исходном виде;
- переключаться на другой язык только по явному запросу пользователя.

## Проект

Заполните для конкретного проекта:

- назначение продукта;
- основные пользователи;
- ключевые сценарии;
- tech stack;
- внешние сервисы.

## Команды

Заполните для проекта:

- Install: `...`
- Dev: `...`
- Test: `...`
- Lint: `...`
- Typecheck: `...`
- Build: `...`

## Структура

- `src/` — основной код
- `docs/` — документация
- `tests/` — тесты
- `scripts/` — безопасные helper-скрипты
- `.hermes/state/` — локальное состояние задач, не для commit

## Обязательный workflow Hermes

Для каждой задачи:

1. Сначала прочитать этот файл.
2. Выполнить workstation gate.
3. Прочитать `~/code/memory.md`, если файл существует.
4. Не редактировать файлы до plan mode.
5. Для нетривиальных задач создать несколько планов:
   - Plan A: safe incremental
   - Plan B: parallel multi-agent
   - Plan C: minimal patch
   - Plan D: security-first
6. Выбрать один план и записать причину выбора.
7. Распределить подзадачи между Shell, Kimi Code, Codex/OpenAI и API models.
8. Реализовывать только пункты выбранного плана.
9. Проверять каждый пункт плана.
10. Запустить доступные проверки.
11. Перед отчетом выполнить secret/security checks.
12. Отправить результат через настроенный approval channel (по умолчанию — agent chat; поддерживаются Telegram, IDE prompt, file-signal) на русском языке.
13. Ждать явного approval перед push в настроенный Git remote.
14. Push делать только в новую ветку с date prefix.

## Ветки

Шаблоны имён веток и защищённые ветки берутся из `config/approval.yaml` глобального skill.

Локальная рабочая ветка:

```text
work/<YYYYMMDD>-<task-slug>
```

Финальная Git-ветка после approval:

```text
<type>/<YYYYMMDD>-<task-slug>
```

Никогда не делай push напрямую в защищённые ветки (`config/approval.yaml` → `protected_branches`): `main`, `master`, `develop`, `production`, `release/*`.

## Запрещено без явного approval

- удалять файлы или директории;
- выполнять database migrations;
- менять production config;
- делать deploy;
- делать force push;
- менять домены, payments, access rights;
- добавлять новые внешние сервисы;
- менять secrets;
- расширять agent permissions;
- менять memory/routing/tool settings.

## Secrets

Не читать, не печатать и не коммитить:

- `.env*`
- private keys
- API tokens
- database dumps
- production credentials
- user personal data

## Проверки

Перед финальным отчетом запусти доступные проверки:

```bash
git diff --check
git status --short
```

Также запускай project-specific команды, если они есть:

- Node.js: `npm run lint`, `npm run typecheck`, `npm test`, `npm run build`
- Python: `pytest`, `ruff check .`
- Flutter: `flutter analyze`, `flutter test`, `flutter build apk --debug`

## Evidence

- Code: вывод test/lint/build.
- UI: screenshots измененных экранов.
- API: реальные request/response.
- Docs: проверенный markdown и diff.
- Security: quick security check.

## Push approval

Разрешением на push считаются только команды:

- `загружай`
- `можно пушить`
- `approve push`
- `push to git`
- `отправить в git`
- `публикуй ветку`

Короткие ответы вроде `ок`, `да`, `норм` не являются разрешением на push.

# 13 — Task Journal and Resume

## Purpose

Каждая задача оставляет append-only аудит-след в `.hermes/history/`. Это даёт:
- **resume-after-restart** — восстановление задачи с точки остановки;
- **audit** — кто что делал, какие проверки, какие коммиты;
- **rollback** — `scripts/rollback-task.*` находит коммиты задачи через journal.

Journal не обязателен для маленьких задач, но включается по умолчанию через `.hermes/config.yaml` → `journal_enabled: true`.

## Файлы journal

```text
.hermes/history/<YYYYMMDD>-<task-slug>.jsonl
```

Каждая строка — JSON-объект, соответствующий `templates/task-journal-entry.schema.json`. Файл append-only: никогда не редактируй и не перезаписывай существующие строки.

## Когда писать в journal

После каждого этапа жизненного цикла записывай событие (`event` + `status`):

| Этап | event | status |
|---|---|---|
| Приём задачи | `intake` | `info` |
| Workstation gate | `workstation_gate` | `done` / `blocked` |
| Memory + state | `memory_state` | `done` |
| Repo discovery | `repo_discovery` | `done` |
| Context scan | `context_scan` | `done` |
| План создан | `plan_created` | `info` |
| План выбран | `plan_selected` | `info` (с `selected_plan`) |
| Routing готов | `routing` | `info` |
| Шаг начат | `step_start` | `wip` (с `step_id`) |
| Шаг выполнен | `step_done` | `done` (с `step_id`) |
| Шаг провален | `step_failed` | `failed` (с `step_id`) |
| Verification | `verification` | `done` / `skipped` |
| Security check | `security_check` | `done` |
| Отчёт отправлен | `report_sent` | `info` |
| Approval запрошен | `approval_requested` | `info` |
| Approval получен | `approval_received` | `done` |
| Ветка создана | `git_branch_created` | `info` (с `branch`) |
| Коммит | `commit` | `info` (с `commit`, `commits`) |
| Push | `pushed` | `done` |
| Финальный отчёт | `final_report` | `done` |
| Rollback | `rollback` | `info` |
| Blocker | `blocked` | `blocked` |
| Возобновление | `resumed` | `info` |

## Как писать

Используй `scripts/task-journal.sh` (или `.ps1`):

```bash
# intake
scripts/task-journal.sh append R1 intake ok --slug add-login-page

# plan selected
scripts/task-journal.sh append R1 plan_selected info --field selected_plan=A --field risk=medium

# step done
scripts/task-journal.sh append R1 step_done done --field step_id=P1

# commit
scripts/task-journal.sh append R1 commit info --field commit=abc1234 --field branch=feature/20260811-add-login-page
```

## Resume после перезапуска

Если задача прервана (краш, новый сеанс, пользователь вернулся позже):

```bash
scripts/task-journal.sh list                    # найти journal
scripts/task-journal.sh resume R1               # контекст: что сделано, что дальше
```

Команда `resume` выводит: task_id, slug, сколько событий записано, последний event, выполненные/проваленные шаги, статус approval/push, список коммитов и **вероятное следующее действие**. Агент читает этот вывод и продолжает с правильной точки, не начиная сначала.

## Правила

- Journal-файлы **не коммитятся** (`.hermes/history/` в `.gitignore`, см. `scripts/init/gitignore.append.tpl`).
- Никогда не перезаписывай и не удаляй строки journal — только append.
- Записывай commit-хэши в `commits`/`commit` — это основа для `rollback-task`.
- Если journal повреждён (строка не парсится как JSON), пропускай строку, не падай.
- Для маленьких задач (одна правка, `plan_only`) journal можно пропустить с пометкой в отчёте.

## Связь с другими references

- `02-memory-and-state.md` — journal ≠ memory; memory хранит стабильные предпочтения, journal — ход конкретной задачи.
- `03-task-lifecycle.md` — каждый шаг state machine пишет событие в journal.
- `09-git-delivery-flow.md` — коммиты и push фиксируются в journal для последующего rollback.

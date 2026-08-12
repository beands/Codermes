# 14 — Rollback

## Purpose

Откатить изменения задачи: показать что будет откатано (dry-run), либо применить `git revert` (безопасно) или `git reset --hard` (опасно). Основано на данных из task journal (`references/13-task-journal-and-resume.md`).

## Когда использовать

- задача пошла не по плану и нужно отменить её коммиты;
- пользователь явно попросил rollback;
- проверка провалилась и проще откатить, чем чинить;
- после approval/push обнаружилась ошибка.

## Скрипт

```bash
scripts/rollback-task.sh <task-id | journal-file>              # dry-run
scripts/rollback-task.sh <task-id | journal-file> --apply      # git revert <commits>
scripts/rollback-task.sh <task-id | journal-file> --apply --reset  # git reset --hard <base>
```

PowerShell: `scripts/rollback-task.ps1 <target> [-Apply] [-Reset]`.

## Два режима отката

### `--apply` (рекомендуется)
Запускает `git revert --no-edit` для каждого коммита задачи (от старых к новым). Создаёт новые revert-коммиты, сохраняет историю, не теряет работу. Возможны конфликты — скрипт остановится и попросит разрешения.

### `--apply --reset` (опасно)
Запускает `git reset --hard <base>`, где base = родитель самого старого коммита задачи. **Теряет все коммиты после base** (включая чужие, если они были). Требует подтверждения вводом имени ветки. Используй только если уверен.

## Safety rules

- **Никогда** не делает force-push. Revert-коммиты публикуются через обычный approval flow (`config/approval.yaml`).
- **Никогда** не удаляет ветки автоматически.
- Dry-run по умолчанию: без `--apply` только печатает что было бы откатано.
- Требует подтверждения для `--reset`.
- Записывает событие `rollback` в journal (`commits`, `mode`, `branch`).

## Что нужно для работы

- journal-файл задачи в `.hermes/history/` с записанными commit-хэшами;
- коммиты должны существовать в текущем репозитории (не rebase-нуты/удалены).

Если journal отсутствует или не содержит коммитов, скрипт сообщит об этом и завершится. В таком случае rollback нужно делать вручную через `git revert <hash>`.

## Связь с другими references

- `09-git-delivery-flow.md` — revert-коммиты публикуются по тому же approval flow, что и обычные.
- `13-task-journal-and-resume.md` — источник данных для rollback; событие `rollback` дописывается обратно.
- `08-security-and-agentic-audit.md` — после rollback полезно перепроверить secret-diff, если задача касалась auth/permissions.

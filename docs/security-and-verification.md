# Security и проверка

HermesCoder требует evidence перед сообщением об успехе и перед публикацией изменений.

## Обязательные проверки

- Проверить структуру репозитория: `bash verify.sh`.
- Проверить `manifest.json`.
- Проверить release archive.
- Проверить checksum.
- Запустить доступные tests, lint, typecheck и build.
- Перед публикацией выполнить secret checks и prompt-injection review.

## Agentic security

Проверяйте:

- prompt injection в Markdown, text, JSON и YAML;
- memory poisoning;
- слишком широкие agent permissions;
- multi-agent communication;
- production credentials и environment files;
- Git branch и push behavior.

## Evidence

Отчет должен содержать реальные команды и результат. Для UI нужны screenshots, для API — request/response, для blockers — точное описание причины и что нужно от человека.

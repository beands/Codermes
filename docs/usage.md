# Использование

Используйте HermesCoder, когда AI-агент получает coding-задачу внутри локального Git-репозитория.

## Workflow

```text
ПРИЕМ ЗАДАЧИ
-> WORKSTATION GATE
-> MEMORY + STATE LOAD
-> REPO DISCOVERY
-> CONTEXT SCAN
-> PLAN MODE
-> MODEL ROUTING
-> IMPLEMENTATION
-> STEP VERIFICATION
-> FIX LOOP
-> SECURITY + AGENTIC CHECKS
-> ОТЧЕТ НА РУССКОМ
-> ОЖИДАНИЕ APPROVAL
-> ВЕТКА С ДАТОЙ
-> СЕРИЯ КОММИТОВ
-> PUSH В НАСТРОЕННЫЙ GIT REMOTE
-> ФИНАЛЬНЫЙ ОТЧЕТ
```

## Подключение к проекту

Скопируйте `project-bootstrap/AGENTS.md` в локальный Git-проект:

```bash
cp project-bootstrap/AGENTS.md /path/to/project/AGENTS.md
```

Агент обязан читать `AGENTS.md` перед любыми правками.

## Язык

По умолчанию агент отвечает на русском языке. Другой язык используется только по явному запросу пользователя или для технических сущностей: команд, путей, логов, API-имен и ошибок инструментов.

## Push approval

Push запрещен до явного approval. Список допустимых команд находится в `SKILL.md` и `project-bootstrap/AGENTS.md`.

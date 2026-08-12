# HermesCoder

![HermesCoder AI Code](hermesaicode.png)

**Основной язык проекта: русский.** Агенты, использующие этот репозиторий и skill `hermescoder`, должны общаться с пользователем на русском языке по умолчанию. Английский используется только для кода, команд, логов, API-имен, ошибок инструментов или если пользователь явно попросил другой язык.

English overview: [docs/en/README.md](docs/en/README.md)

HermesCoder — бесплатный глобальный skill и workflow для AI-разработки в локальных Git-проектах. Он задает единый порядок работы для Hermes Agent, Codex CLI, Kimi Code, Cursor, Claude Code, OpenCode, Devin, Kiro и других AI-агентов: принять задачу, изучить проект, составить план, выбрать подходящую модель/CLI, реализовать, проверить, отчитаться и публиковать изменения только после явного разрешения.

HermesCoder не является skill только для Gitea. Gitea — это один из поддерживаемых Git remote наряду с GitHub, GitLab, Forgejo и bare Git server.

## Зачем нужен HermesCoder

AI-агенты часто сразу переходят к правкам, используют одну модель для всего, пропускают проверку результата или пытаются отправить изменения без подтверждения. HermesCoder превращает работу с задачей в управляемый процесс:

```text
ПРИЕМ ЗАДАЧИ
-> ПРОВЕРКА РАБОЧЕЙ СТАНЦИИ
-> ЗАГРУЗКА ПАМЯТИ И STATE
-> ИЗУЧЕНИЕ РЕПОЗИТОРИЯ
-> СКАН КОНТЕКСТА
-> РЕЖИМ ПЛАНА
-> МАРШРУТИЗАЦИЯ МОДЕЛЕЙ
-> РЕАЛИЗАЦИЯ
-> ПРОВЕРКА
-> SECURITY-ПРОВЕРКИ
-> ОТЧЕТ
-> ЯВНОЕ РАЗРЕШЕНИЕ
-> ВЕТКА С ДАТОЙ
-> СЕРИЯ КОММИТОВ
-> PUSH В НАСТРОЕННЫЙ REMOTE
-> ФИНАЛЬНЫЙ ОТЧЕТ
```

## Основной skill

Устанавливаемый skill находится здесь:

```text
skills/hermescoder/
```

Внутренний workflow называется **Hermes Project Flow**. Публичное имя пакета и skill — **HermesCoder**.

## Поддерживаемые агенты и CLI

- Hermes Agent
- Codex CLI / OpenAI CLI
- Kimi Code
- Cursor
- Claude Code
- OpenCode
- Devin
- Kiro
- Любой AI-агент, который умеет читать `SKILL.md` и связанные reference-файлы

## Поддерживаемые Git remote

- GitHub
- GitLab
- Gitea
- Forgejo
- Bare Git server

## Установка

Из клонированного репозитория:

```bash
bash verify.sh
bash install.sh
```

Путь установки по умолчанию:

```text
~/.hermes/skills/beandsmedia/hermescoder/
```

Windows PowerShell:

```powershell
.\install.ps1
```

## Подключение к локальному проекту

Скопируйте bootstrap-файл в локальный Git-проект:

```bash
cp project-bootstrap/AGENTS.md /path/to/project/AGENTS.md
```

После этого попросите агента использовать HermesCoder перед любыми правками проекта.

## Проверка

```bash
bash verify.sh
python -m json.tool manifest.json
```

`verify.sh` проверяет структуру репозитория, валидность manifest, архив, checksum, обязательные references/templates/scripts и отсутствие старых Gitea-specific названий.

## Правило языка для агентов

Агент должен:

- отвечать пользователю на русском языке по умолчанию;
- писать планы, отчеты, риски и финальные сообщения на русском;
- оставлять команды, имена файлов, API-поля и ошибки инструментов в исходном виде;
- переключаться на другой язык только по явному запросу пользователя;
- не считать короткие ответы вроде `ок`, `да`, `норм` разрешением на push.

## Approval перед push

HermesCoder запрещает push в любой Git remote без явного разрешения.

Единый источник правил — `skills/hermescoder/config/approval.yaml`. Разрешением считаются только команды из `push_approval.valid_commands` (например `approve push`, `загружай`, `можно пушить`, `push to git`, `отправить в git`, `публикуй ветку`). Защищённые ветки и недопустимые ответы тоже описаны в config.

## Документация

- [Архитектура](docs/architecture.md)
- [Установка](docs/installation.md)
- [Использование](docs/usage.md)
- [Маршрутизация моделей](docs/model-routing.md)
- [Загрузка в агентов и CLI](docs/agent-loading.md)
- [Security и проверка](docs/security-and-verification.md)

## Структура репозитория

```text
.
├── README.md
├── hermesaicode.png
├── manifest.json
├── install.sh
├── install.ps1
├── verify.sh
├── dist/
├── docs/
├── project-bootstrap/
│   └── AGENTS.md
└── skills/
    └── hermescoder/
        ├── SKILL.md
        ├── references/
        ├── templates/
        ├── scripts/
        ├── config/
        └── local-skill-notes/
```

## Автор

BeAnds Media
https://beands-media.ru

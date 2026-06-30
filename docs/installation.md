# Установка

Склонируйте репозиторий:

```bash
git clone <repo-url> hermescoder
cd hermescoder
```

Перед установкой запустите проверку:

```bash
bash verify.sh
```

Установка через Unix-like shell:

```bash
bash install.sh
```

Установка через Windows PowerShell:

```powershell
.\install.ps1
```

Путь установки по умолчанию:

```text
~/.hermes/skills/beandsmedia/hermescoder/
```

Можно указать свой путь:

```bash
HERMESCODER_INSTALL_DIR="$HOME/.codex/skills/hermescoder" bash install.sh
```

```powershell
$env:HERMESCODER_INSTALL_DIR="$HOME\.codex\skills\hermescoder"
.\install.ps1
```

После установки перезапустите агента или попросите его заново загрузить список skills.

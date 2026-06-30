# Installation

Clone the repository locally:

```bash
git clone <repo-url> hermescoder
cd hermescoder
```

Verify before installation:

```bash
bash verify.sh
```

Install on Unix-like shells:

```bash
bash install.sh
```

Install on Windows PowerShell:

```powershell
.\install.ps1
```

Default install path:

```text
~/.hermes/skills/beandsmedia/hermescoder/
```

To override the install path:

```bash
HERMESCODER_INSTALL_DIR="$HOME/.codex/skills/hermescoder" bash install.sh
```

```powershell
$env:HERMESCODER_INSTALL_DIR="$HOME\.codex\skills\hermescoder"
.\install.ps1
```

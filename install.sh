#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="$ROOT_DIR/manifest.json"
DEST="${HERMESCODER_INSTALL_DIR:-$HOME/.hermes/skills/beandsmedia/hermescoder}"

need_bin() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "ERROR: required command not found: $1"
    exit 1
  }
}

need_bin git
need_bin sha256sum

PYTHON_CMD=""
if command -v python3 >/dev/null 2>&1 && python3 - <<'PY' >/dev/null 2>&1
import sys
sys.exit(0 if sys.version_info >= (3, 8) else 1)
PY
then
  PYTHON_CMD="python3"
elif command -v python >/dev/null 2>&1 && python - <<'PY' >/dev/null 2>&1
import sys
sys.exit(0 if sys.version_info >= (3, 8) else 1)
PY
then
  PYTHON_CMD="python"
elif command -v py >/dev/null 2>&1 && py -3 - <<'PY' >/dev/null 2>&1
import sys
sys.exit(0 if sys.version_info >= (3, 8) else 1)
PY
then
  PYTHON_CMD="py -3"
else
  echo "ERROR: Python 3.8+ not found"
  exit 1
fi

if [ ! -f "$MANIFEST" ]; then
  echo "ERROR: manifest.json not found"
  exit 1
fi

# Derive archive path/version dynamically from manifest.json.
ARCHIVE_REL="$($PYTHON_CMD - <<'PY'
import json
print(json.load(open("manifest.json", encoding="utf-8"))["archive"]["file"])
PY
)"
VERSION="$($PYTHON_CMD - <<'PY'
import json
print(json.load(open("manifest.json", encoding="utf-8"))["version"])
PY
)"
ARCHIVE="$ROOT_DIR/$ARCHIVE_REL"
ARCHIVE_ROOT="hermescoder-skill-v${VERSION}"

if [ ! -f "$ARCHIVE" ]; then
  echo "ERROR: archive not found: $ARCHIVE_REL"
  exit 1
fi

EXPECTED_SHA="$($PYTHON_CMD - <<'PY'
import json
with open("manifest.json", "r", encoding="utf-8") as f:
    print(json.load(f)["archive"]["sha256"])
PY
)"
ACTUAL_SHA="$(sha256sum "$ARCHIVE" | awk '{print $1}')"

if [ "$EXPECTED_SHA" != "$ACTUAL_SHA" ]; then
  echo "ERROR: checksum mismatch"
  echo "Expected: $EXPECTED_SHA"
  echo "Actual:   $ACTUAL_SHA"
  exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

if command -v unzip >/dev/null 2>&1; then
  unzip -q "$ARCHIVE" -d "$TMP_DIR"
else
  $PYTHON_CMD - <<PY
import zipfile
with zipfile.ZipFile("$ARCHIVE") as z:
    z.extractall("$TMP_DIR")
PY
fi
SRC="$TMP_DIR/$ARCHIVE_ROOT/skills/hermescoder"

if [ ! -f "$SRC/SKILL.md" ]; then
  echo "ERROR: unpacked archive does not contain skills/hermescoder/SKILL.md"
  exit 1
fi

mkdir -p "$(dirname "$DEST")"
if [ -e "$DEST" ]; then
  BACKUP="$DEST.backup.$(date +%Y%m%d-%H%M%S)"
  mv "$DEST" "$BACKUP"
  echo "Backup: $BACKUP"
fi

cp -R "$SRC" "$DEST"
chmod +x "$DEST/scripts/"*.sh 2>/dev/null || true

echo "Installed: $DEST"
echo "Status: INSTALLED"

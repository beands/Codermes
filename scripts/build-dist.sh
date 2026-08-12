#!/usr/bin/env bash
# build-dist.sh — build the HermesCoder distribution archive.
#
# Produces:
#   dist/hermescoder-skill-v<VERSION>.zip   (with root dir hermescoder-skill-v<VERSION>/)
#   dist/SHA256SUMS                          (single-line checksum)
# Updates:
#   manifest.json -> archive.file + archive.sha256
#
# Usage:
#   bash scripts/build-dist.sh              # version from manifest.json
#   bash scripts/build-dist.sh --skip-verify  # skip verify.sh (not recommended)
#
# Requires: git, python3 (>=3.8), zip (or python zipfile fallback).
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

SKIP_VERIFY=0
[ "${1:-}" = "--skip-verify" ] && SKIP_VERIFY=1

PYTHON_CMD=""
# Find a Python 3.8+ that actually works. On Windows, `python`/`python3` may be
# Microsoft Store stubs that exit non-zero; prefer `py -3`, then version-test the rest.
find_python() {
  if command -v py >/dev/null 2>&1 && py -3 - <<'PY' >/dev/null 2>&1
import sys
sys.exit(0 if sys.version_info >= (3, 8) else 1)
PY
  then
    PYTHON_CMD="py -3"; return 0
  fi
  for c in python3 python; do
    if command -v "$c" >/dev/null 2>&1 && "$c" - <<'PY' >/dev/null 2>&1
import sys
sys.exit(0 if sys.version_info >= (3, 8) else 1)
PY
    then
      PYTHON_CMD="$c"; return 0
    fi
  done
  return 1
}
find_python || { echo "ERROR: python 3.8+ not found" >&2; exit 1; }

echo "== HermesCoder distribution build =="

# --- version ---
VERSION="$($PYTHON_CMD - <<'PY'
import json
print(json.load(open("manifest.json", encoding="utf-8"))["version"])
PY
)"
echo "Version: $VERSION"

ARCHIVE_NAME="hermescoder-skill-v${VERSION}.zip"
ROOT_DIR_NAME="hermescoder-skill-v${VERSION}"
ARCHIVE="dist/$ARCHIVE_NAME"

# --- verify first (unless skipped) ---
if [ "$SKIP_VERIFY" -ne 1 ]; then
  echo
  echo "-- Running verify.sh (structural checks) --"
  # We skip archive/checksum checks during build because we are rebuilding them.
  # Run only template + scenario validators; full verify.sh runs after build.
  $PYTHON_CMD scripts/validate-templates.py
  if [ -f tests/run-scenarios.py ]; then
    $PYTHON_CMD tests/run-scenarios.py
  fi
else
  echo "-- Skipping validators (--skip-verify) --"
fi

# --- prepare staging dir ---
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
STAGE_ROOT="$STAGE/$ROOT_DIR_NAME"
mkdir -p "$STAGE_ROOT"

echo
echo "-- Staging files --"
# Files to include in the archive (mirrors install expectations).
# Skill tree is the primary artifact; docs + bootstrap + README for self-contained use.
mkdir -p "$STAGE_ROOT/skills"
cp -R skills/hermescoder "$STAGE_ROOT/skills/hermescoder"
cp -R docs "$STAGE_ROOT/docs"
cp -R project-bootstrap "$STAGE_ROOT/project-bootstrap"
cp README.md CHANGELOG.md LICENSE SECURITY.md CONTRIBUTING.md "$STAGE_ROOT/" 2>/dev/null || true
cp hermesaicode.png "$STAGE_ROOT/" 2>/dev/null || true
# Do NOT include dist/ itself, .git, scripts/ (build helpers), tests (dev-only).

# --- chmod scripts ---
chmod +x "$STAGE_ROOT"/skills/hermescoder/scripts/*.sh 2>/dev/null || true

# --- build zip ---
echo
echo "-- Building $ARCHIVE_NAME --"
mkdir -p "$ROOT/dist"
rm -f "$ROOT/$ARCHIVE"
if command -v zip >/dev/null 2>&1; then
  (cd "$STAGE" && zip -qr "$ROOT/$ARCHIVE" "$ROOT_DIR_NAME")
else
  $PYTHON_CMD - "$STAGE" "$ROOT/$ARCHIVE" "$ROOT_DIR_NAME" <<'PY'
import sys, zipfile
from pathlib import Path
stage, out, root_name = sys.argv[1:4]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    base = Path(stage)
    for p in base.rglob("*"):
        if p.is_file():
            z.write(p, p.relative_to(base))
print(f"zip written: {out}")
PY
fi

# --- checksum ---
SHA="$(sha256sum "$ROOT/$ARCHIVE" | awk '{print $1}')"
echo "$SHA  $ARCHIVE_NAME" > "$ROOT/dist/SHA256SUMS"
echo "SHA256: $SHA"
echo "Written: dist/SHA256SUMS"

# --- update manifest ---
$PYTHON_CMD - "$SHA" "$ARCHIVE_NAME" <<'PY'
import json, sys
sha, name = sys.argv[1:3]
p = "manifest.json"
data = json.load(open(p, encoding="utf-8"))
data["archive"]["file"] = f"dist/{name}"
data["archive"]["sha256"] = sha
with open(p, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2, ensure_ascii=False)
    f.write("\n")
print(f"Updated manifest.json: archive.file=dist/{name}")
PY

# --- sanity: test archive integrity ---
echo
echo "-- Archive integrity test --"
if command -v unzip >/dev/null 2>&1; then
  unzip -t "$ROOT/$ARCHIVE" >/dev/null && echo "zip test: OK"
else
  $PYTHON_CMD - "$ROOT/$ARCHIVE" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    bad = z.testzip()
    assert bad is None, bad
print("zip test: OK")
PY
fi

# --- verify the skill path exists inside the archive ---
$PYTHON_CMD - "$ROOT/$ARCHIVE" "$ROOT_DIR_NAME" <<'PY'
import sys, zipfile
with zipfile.ZipFile(sys.argv[1]) as z:
    names = z.namelist()
    expect = f"{sys.argv[2]}/skills/hermescoder/SKILL.md"
    assert expect in names, f"missing {expect} in archive"
    print(f"archive contains: {expect}")
PY

# --- final verify (now checks archive + checksum) ---
if [ "$SKIP_VERIFY" -ne 1 ] && [ -f verify.sh ]; then
  echo
  echo "-- Full verify.sh (post-build) --"
  if bash verify.sh; then
    echo "Status: BUILD_OK"
  else
    echo "WARN: verify.sh reported errors after build — inspect output above." >&2
    exit 1
  fi
fi

echo
echo "== Build complete =="
echo "Archive: $ARCHIVE"
echo "Size: $(wc -c < "$ROOT/$ARCHIVE" | tr -d ' ') bytes"
echo "SHA256: $SHA"
echo "Status: BUILD_OK"

#!/usr/bin/env bash
set -u

ERRORS=0
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PYTHON_CMD=""

fail() {
  echo "ERROR: $1"
  ERRORS=$((ERRORS+1))
}

require_file() {
  [ -f "$ROOT_DIR/$1" ] || fail "missing file: $1"
}

require_dir() {
  [ -d "$ROOT_DIR/$1" ] || fail "missing directory: $1"
}

find_python() {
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
    fail "Python 3.8+ not found"
  fi
}

cd "$ROOT_DIR" || exit 1
find_python

# Derive archive path/version dynamically from manifest.json (no hardcoding).
VERSION="$($PYTHON_CMD - <<'PY'
import json
print(json.load(open("manifest.json", encoding="utf-8"))["version"])
PY
)"
ARCHIVE_REL="dist/hermescoder-skill-v${VERSION}.zip"
ARCHIVE="$ROOT_DIR/$ARCHIVE_REL"
ARCHIVE_ROOT="hermescoder-skill-v${VERSION}"

for file in README.md CHANGELOG.md LICENSE SECURITY.md CONTRIBUTING.md manifest.json install.sh install.ps1 verify.sh .gitignore .github/workflows/validate.yml project-bootstrap/AGENTS.md skills/hermescoder/SKILL.md scripts/validate-templates.py; do
  require_file "$file"
done

for dir in docs dist skills/hermescoder/references skills/hermescoder/templates skills/hermescoder/scripts skills/hermescoder/config tests tests/fixtures; do
  require_dir "$dir"
done

for doc in architecture.md installation.md usage.md model-routing.md agent-loading.md security-and-verification.md; do
  require_file "docs/$doc"
done

for ref in 00-workstation-gate.md 01-global-rules.md 02-memory-and-state.md 03-task-lifecycle.md 04-plan-mode.md 05-model-routing.md 06-execution.md 07-verification.md 08-security-and-agentic-audit.md 09-git-delivery-flow.md 10-telegram-reporting.md 11-cli-adapters.md 12-local-skills-compatibility.md 13-task-journal-and-resume.md 14-rollback.md; do
  require_file "skills/hermescoder/references/$ref"
done

for template in task-intake.template.md plan.template.md state.template.md verification-report.template.md security-report.template.md telegram-status.template.md hermes-supervisor-prompt.template.md model-routing.matrix.yaml capability-mapping.yaml agent-assignment.schema.json task-journal-entry.schema.json; do
  require_file "skills/hermescoder/templates/$template"
done

for cfg in approval.yaml; do
  require_file "skills/hermescoder/config/$cfg"
done

for script in detect-project.sh quick-security-check.sh pre-push-guard.sh hermes-init.sh hermes-plan.sh task-journal.sh rollback-task.sh; do
  require_file "skills/hermescoder/scripts/$script"
  grep -q "set -euo pipefail" "skills/hermescoder/scripts/$script" || fail "script missing strict mode: $script"
done

for tpl in init/AGENTS.md.tpl init/gitignore.append.tpl init/project-config.yaml.tpl; do
  require_file "skills/hermescoder/scripts/$tpl"
done

for ps1 in hermes-init.ps1 hermes-plan.ps1 task-journal.ps1 rollback-task.ps1; do
  require_file "skills/hermescoder/scripts/$ps1"
done

$PYTHON_CMD -m json.tool manifest.json >/dev/null 2>&1 || fail "manifest.json is invalid JSON"
$PYTHON_CMD -m json.tool skills/hermescoder/templates/agent-assignment.schema.json >/dev/null 2>&1 || fail "agent-assignment.schema.json is invalid JSON"
$PYTHON_CMD -m json.tool skills/hermescoder/templates/task-journal-entry.schema.json >/dev/null 2>&1 || fail "task-journal-entry.schema.json is invalid JSON"

$PYTHON_CMD - <<'PY' >/dev/null 2>&1
from pathlib import Path
text = Path("skills/hermescoder/SKILL.md").read_text(encoding="utf-8")
assert text.startswith("---\n")
head = text.split("---", 2)[1].strip().splitlines()
keys = [line.split(":", 1)[0] for line in head if ":" in line and not line.startswith(" ")]
assert keys == ["name", "description"], keys
assert "name: hermescoder" in text
PY
if [ "$?" -ne 0 ]; then
  fail "SKILL.md frontmatter must contain only name and description for Codex compatibility"
fi

if [ -n "$PYTHON_CMD" ]; then
  $PYTHON_CMD - <<'PY' >/dev/null 2>&1
from pathlib import Path
text = Path("skills/hermescoder/templates/model-routing.matrix.yaml").read_text(encoding="utf-8")
assert "version:" in text
assert "routing:" in text
assert "approval_gate:" in text
PY
  [ "$?" -eq 0 ] || fail "model-routing.matrix.yaml failed basic validation"

  $PYTHON_CMD - <<'PY' >/dev/null 2>&1
from pathlib import Path
text = Path("skills/hermescoder/templates/capability-mapping.yaml").read_text(encoding="utf-8")
assert "capabilities:" in text
assert "task_class_to_capability:" in text
assert "agents:" in text
PY
  [ "$?" -eq 0 ] || fail "capability-mapping.yaml failed basic validation"

  $PYTHON_CMD - <<'PY' >/dev/null 2>&1
from pathlib import Path
text = Path("skills/hermescoder/config/approval.yaml").read_text(encoding="utf-8")
assert "push_approval:" in text
assert "valid_commands:" in text
assert "protected_branches:" in text
assert "approval_channel:" in text
PY
  [ "$?" -eq 0 ] || fail "config/approval.yaml failed basic validation"
fi

# Run full template/schema/cross-ref validation if available.
if [ -f "scripts/validate-templates.py" ]; then
  if $PYTHON_CMD scripts/validate-templates.py >/tmp/hermescoder-tplval.log 2>&1; then
    echo "Template validation: OK"
  else
    cat /tmp/hermescoder-tplval.log
    fail "scripts/validate-templates.py reported errors"
  fi
  rm -f /tmp/hermescoder-tplval.log
fi

SCAN_PATHS=(README.md CHANGELOG.md SECURITY.md CONTRIBUTING.md manifest.json install.sh install.ps1 verify.sh docs project-bootstrap skills/hermescoder .github scripts tests)
OLD_GLOBAL="hermes-gitea-global""-skill"
OLD_SKILL="hermes-gitea""-project-flow"
if grep -RniE --exclude=verify.sh "$OLD_GLOBAL|$OLD_SKILL" "${SCAN_PATHS[@]}" >/tmp/hermescoder-old-names.txt 2>/dev/null; then
  cat /tmp/hermescoder-old-names.txt
  fail "forbidden old project names found in publishable files"
fi
rm -f /tmp/hermescoder-old-names.txt

if [ -d "skills/$OLD_SKILL" ]; then
  fail "old Gitea-specific skill folder must not be published"
fi

if [ ! -f "$ARCHIVE" ]; then
  fail "missing archive: $ARCHIVE_REL"
else
  if command -v unzip >/dev/null 2>&1; then
    unzip -t "$ARCHIVE" >/dev/null || fail "archive test failed"
  else
    $PYTHON_CMD - <<PY >/dev/null 2>&1
import zipfile
with zipfile.ZipFile("$ARCHIVE") as z:
    bad = z.testzip()
    assert bad is None, bad
PY
    [ "$?" -eq 0 ] || fail "archive test failed"
  fi

  $PYTHON_CMD - "$ARCHIVE" "$ARCHIVE_ROOT" <<'PY' >/dev/null 2>&1
import zipfile, sys
archive, root = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(archive) as z:
    names = set(z.namelist())
    assert f"{root}/skills/hermescoder/SKILL.md" in names, f"missing {root}/skills/hermescoder/SKILL.md"
PY
  [ "$?" -eq 0 ] || fail "archive missing POSIX skill path"

  if [ -f dist/SHA256SUMS ]; then
    if command -v sha256sum >/dev/null 2>&1; then
      (cd dist && sha256sum -c SHA256SUMS >/dev/null) || fail "SHA256SUMS check failed"
    else
      $PYTHON_CMD - <<'PY' >/dev/null 2>&1
from pathlib import Path
import hashlib
line = Path("dist/SHA256SUMS").read_text(encoding="utf-8").strip()
expected, name = line.split(None, 1)
name = name.lstrip("*")
actual = hashlib.sha256(Path("dist") / name).hexdigest()
assert actual == expected, (actual, expected)
PY
      [ "$?" -eq 0 ] || fail "SHA256SUMS check failed"
    fi
  else
    fail "missing dist/SHA256SUMS"
  fi

  $PYTHON_CMD - <<'PY' >/dev/null 2>&1
import json, hashlib
from pathlib import Path
manifest = json.loads(Path("manifest.json").read_text(encoding="utf-8"))
archive = Path(manifest["archive"]["file"])
actual = hashlib.sha256(archive.read_bytes()).hexdigest()
assert manifest["archive"]["sha256"] == actual, (manifest["archive"]["sha256"], actual)
PY
  [ "$?" -eq 0 ] || fail "manifest archive sha256 does not match archive"
fi

if [ "$ERRORS" -eq 0 ]; then
  echo "VERIFICATION PASSED"
  exit 0
fi

echo "VERIFICATION FAILED: $ERRORS error(s)"
exit 1

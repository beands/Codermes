#!/usr/bin/env python3
"""Validate HermesCoder templates, schemas and YAML config.

Checks:
  1. JSON schemas (agent-assignment.schema.json, task-journal-entry.schema.json)
     parse as valid JSON Schema draft 2020-12.
  2. YAML files (model-routing.matrix.yaml, capability-mapping.yaml,
     config/approval.yaml) parse and contain required structural keys.
  3. capability-mapping.yaml consistency: every capability referenced in
     task_class_to_capability exists in `capabilities`.
  4. approval.yaml consistency: valid_commands non-empty, protected_branches
     non-empty, approval_channel.default is one of supported keys.
  5. SKILL.md cross-references: every `references/NN-*.md` mentioned in the
     mandatory load order exists on disk.

Exit code 0 = all checks passed, 1 = one or more failures.

Optional deps: pyyaml (for YAML). If unavailable, YAML checks are skipped
with a warning. jsonschema is optional; if present, schemas are validated
against the meta-schema, otherwise only JSON-parse is checked.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILL = ROOT / "skills" / "hermescoder"
TEMPLATES = SKILL / "templates"
CONFIG = SKILL / "config"

errors: list[str] = []
warnings: list[str] = []


def fail(msg: str) -> None:
    errors.append(msg)


def warn(msg: str) -> None:
    warnings.append(msg)


# ---------------------------------------------------------------------------
# JSON / JSON Schema
# ---------------------------------------------------------------------------
def check_json_schemas() -> None:
    print("== JSON schemas ==")
    schema_files = [
        TEMPLATES / "agent-assignment.schema.json",
        TEMPLATES / "task-journal-entry.schema.json",
    ]
    try:
        import jsonschema  # type: ignore
        from jsonschema import Draft202012Validator
        have_jsonschema = True
    except Exception:
        have_jsonschema = False
        warn("jsonschema not installed; skipping meta-schema validation")

    for sf in schema_files:
        if not sf.is_file():
            fail(f"missing schema file: {sf.relative_to(ROOT)}")
            continue
        try:
            schema = json.loads(sf.read_text(encoding="utf-8"))
        except json.JSONDecodeError as e:
            fail(f"invalid JSON in {sf.name}: {e}")
            continue
        print(f"  OK json parse: {sf.name}")
        if have_jsonschema:
            try:
                Draft202012Validator.check_schema(schema)
                print(f"  OK meta-schema: {sf.name}")
            except Exception as e:
                fail(f"{sf.name} is not a valid JSON Schema: {e}")

    # Validate a sample agent-assignment instance against its schema.
    if have_jsonschema:
        as_path = TEMPLATES / "agent-assignment.schema.json"
        if as_path.is_file():
            schema = json.loads(as_path.read_text(encoding="utf-8"))
            sample = {
                "task_id": "R1",
                "repo": "demo",
                "selected_plan": "A",
                "execution_mode": "auto_execute_selected_plan",
                "assignments": [
                    {
                        "id": "P1",
                        "owner": "coder",
                        "mode": "write",
                        "task": "do thing",
                        "output": "file",
                        "verification": ["npm test"],
                    }
                ],
                "approval_gate": {
                    "push_requires_approval": True,
                    "verify_sender_identity": True,
                    "valid_commands": ["approve push"],
                },
            }
            try:
                jsonschema.validate(sample, schema)
                print("  OK sample agent-assignment validates against schema")
            except jsonschema.ValidationError as e:
                fail(f"sample agent-assignment does not validate: {e.message}")


# ---------------------------------------------------------------------------
# YAML
# ---------------------------------------------------------------------------
def _load_yaml(path: Path):
    try:
        import yaml  # type: ignore
    except Exception:
        return None, "pyyaml not installed"
    try:
        return yaml.safe_load(path.read_text(encoding="utf-8")), None
    except yaml.YAMLError as e:
        return None, str(e)


def check_yaml_files() -> None:
    print("== YAML files ==")
    targets = [
        (TEMPLATES / "model-routing.matrix.yaml", {"version", "routing", "approval_gate"}),
        (TEMPLATES / "capability-mapping.yaml", {"capabilities", "task_class_to_capability", "agents"}),
        (CONFIG / "approval.yaml", {"version", "push_approval", "protected_branches", "approval_channel"}),
    ]
    loaded = {}
    for path, required_keys in targets:
        rel = path.relative_to(ROOT)
        if not path.is_file():
            fail(f"missing YAML: {rel}")
            continue
        data, err = _load_yaml(path)
        if err:
            warn(f"cannot parse {rel}: {err}")
            continue
        if not isinstance(data, dict):
            fail(f"{rel}: top-level YAML is not a mapping")
            continue
        missing = required_keys - set(data)
        if missing:
            fail(f"{rel}: missing keys: {sorted(missing)}")
            continue
        print(f"  OK yaml: {rel}")
        loaded[rel.name] = data

    # capability-mapping consistency
    cm = loaded.get("capability-mapping.yaml")
    if cm:
        caps = set(cm.get("capabilities", {}).keys())
        tcc = cm.get("task_class_to_capability", {})
        for task_class, cap in tcc.items():
            if cap not in caps:
                fail(f"capability-mapping.yaml: task_class '{task_class}' -> unknown capability '{cap}'")
        if caps:
            print(f"  OK capability-mapping: {len(caps)} capabilities, {len(tcc)} task classes consistent")

    # approval.yaml consistency
    ap = loaded.get("approval.yaml")
    if ap:
        pa = ap.get("push_approval", {})
        cmds = pa.get("valid_commands", [])
        if not cmds:
            fail("approval.yaml: push_approval.valid_commands is empty")
        elif len(cmds) != len(set(cmds)):
            fail("approval.yaml: duplicate entries in push_approval.valid_commands")
        pb = ap.get("protected_branches", [])
        if not pb:
            fail("approval.yaml: protected_branches is empty")
        ac = ap.get("approval_channel", {})
        supported = set(ac.get("supported", {}).keys())
        default = ac.get("default")
        if default and supported and default not in supported:
            fail(f"approval.yaml: approval_channel.default='{default}' not in supported={sorted(supported)}")
        if cmds and pb and supported:
            print(f"  OK approval.yaml: {len(cmds)} commands, {len(pb)} protected branches, "
                  f"{len(supported)} channels, default='{default}'")


# ---------------------------------------------------------------------------
# SKILL.md cross-references
# ---------------------------------------------------------------------------
def check_skill_crossrefs() -> None:
    print("== SKILL.md cross-references ==")
    skill_md = SKILL / "SKILL.md"
    if not skill_md.is_file():
        fail("missing skills/hermescoder/SKILL.md")
        return
    text = skill_md.read_text(encoding="utf-8")
    refs = sorted(set(re.findall(r"references/(\d{2}-[A-Za-z0-9_-]+\.md)", text)))
    missing = []
    for r in refs:
        p = SKILL / "references" / r
        if not p.is_file():
            missing.append(r)
    if missing:
        fail(f"SKILL.md references files that do not exist: {missing}")
    else:
        print(f"  OK {len(refs)} references in SKILL.md all exist: {refs}")

    # Templates referenced in SKILL.md
    tpl_refs = sorted(set(re.findall(r"templates/([A-Za-z0-9_.-]+\.(?:yaml|json|md))", text)))
    tpl_missing = [t for t in tpl_refs if not (TEMPLATES / t).is_file()]
    if tpl_missing:
        fail(f"SKILL.md references templates that do not exist: {tpl_missing}")
    elif tpl_refs:
        print(f"  OK {len(tpl_refs)} template refs in SKILL.md all exist")


# ---------------------------------------------------------------------------
# Scripts have strict mode (bash)
# ---------------------------------------------------------------------------
def check_scripts_strict() -> None:
    print("== scripts strict mode ==")
    sdir = SKILL / "scripts"
    sh_files = sorted(sdir.glob("*.sh"))
    for s in sh_files:
        txt = s.read_text(encoding="utf-8")
        if "set -euo pipefail" not in txt and "set -eu" not in txt:
            fail(f"script missing strict mode (set -euo pipefail): {s.relative_to(ROOT)}")
    print(f"  OK {len(sh_files)} bash scripts checked")


# ---------------------------------------------------------------------------
def main() -> int:
    check_json_schemas()
    check_yaml_files()
    check_skill_crossrefs()
    check_scripts_strict()

    print()
    for w in warnings:
        print(f"WARN: {w}")
    if errors:
        print(f"TEMPLATE VALIDATION FAILED: {len(errors)} error(s)")
        for e in errors:
            print(f"  - {e}")
        return 1
    print("TEMPLATE VALIDATION PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())

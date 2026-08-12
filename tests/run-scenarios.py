#!/usr/bin/env python3
"""Run HermesCoder regression scenarios.

For each fixture in tests/fixtures/*.json, verify:
  1. Fixture itself is valid against an implicit fixture schema (keys/types).
  2. expected_capabilities exist in capability-mapping.yaml.
  3. expected_plan is one of A/B/C/D.
  4. escalation_reasons (if present) are a subset of escalate_when in mapping.
  5. A sample agent-assignment built from the fixture validates against
     agent-assignment.schema.json.

Exit 0 = all scenarios pass, 1 = one or more failed.

Optional deps: pyyaml, jsonschema. If missing, relevant sub-checks are skipped
with a warning but the scenario still validates structural basics.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILL = ROOT / "skills" / "hermescoder"
TEMPLATES = SKILL / "templates"
FIXTURES = ROOT / "tests" / "fixtures"

errors: list[str] = []
warnings: list[str] = []

VALID_PLANS = {"A", "B", "C", "D"}
VALID_RISKS = {"low", "medium", "high"}
VALID_VLEVELS = {"V0", "V1", "V2", "V3", "V4"}


def fail(msg: str) -> None:
    errors.append(msg)


def warn(msg: str) -> None:
    warnings.append(msg)


def load_yaml(path: Path):
    try:
        import yaml  # type: ignore
    except Exception:
        return None, "pyyaml not installed"
    try:
        return yaml.safe_load(path.read_text(encoding="utf-8")), None
    except Exception as e:
        return None, str(e)


def check_fixture(path: Path, cm: dict | None, assignment_schema: dict | None) -> None:
    name = path.name
    print(f"-- scenario: {name} --")
    try:
        fx = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as e:
        fail(f"{name}: invalid JSON: {e}")
        return

    # Required keys
    for key in ("name", "description", "task", "expected_plan", "risk",
                "expected_capabilities", "expected_verification_level"):
        if key not in fx:
            fail(f"{name}: missing key '{key}'")

    if fx.get("expected_plan") not in VALID_PLANS:
        fail(f"{name}: expected_plan='{fx.get('expected_plan')}' not in {sorted(VALID_PLANS)}")

    if fx.get("risk") not in VALID_RISKS:
        fail(f"{name}: risk='{fx.get('risk')}' not in {sorted(VALID_RISKS)}")

    if fx.get("expected_verification_level") not in VALID_VLEVELS:
        fail(f"{name}: expected_verification_level='{fx.get('expected_verification_level')}' "
             f"not in {sorted(VALID_VLEVELS)}")

    caps = fx.get("expected_capabilities", [])
    if not isinstance(caps, list) or not caps:
        fail(f"{name}: expected_capabilities must be a non-empty list")
    elif cm:
        known_caps = set(cm.get("capabilities", {}).keys())
        for c in caps:
            if c not in known_caps:
                fail(f"{name}: expected_capability '{c}' not in capability-mapping.yaml "
                     f"(known: {sorted(known_caps)})")

    # escalation reasons subset check
    reasons = fx.get("escalation_reasons", [])
    if reasons and cm:
        known_reasons = set(cm.get("escalate_when", []))
        for r in reasons:
            if r not in known_reasons:
                fail(f"{name}: escalation_reason '{r}' not in capability-mapping escalate_when")

    # escalation flag vs risk sanity
    if fx.get("risk") == "high" and not fx.get("expected_escalation"):
        warn(f"{name}: risk=high but expected_escalation=false — unusual")

    # Build and validate a sample agent-assignment from the fixture.
    if assignment_schema is not None:
        try:
            import jsonschema  # type: ignore
        except Exception:
            warn(f"{name}: jsonschema not installed; skipping assignment validation")
        else:
            assignment = {
                "task_id": "R1",
                "repo": "scenario-demo",
                "selected_plan": fx.get("expected_plan", "A"),
                "execution_mode": "auto_execute_selected_plan",
                "risk": fx.get("risk", "medium"),
                "assignments": [
                    {
                        "id": f"P{i+1}",
                        "owner": cap,
                        "mode": "write",
                        "task": fx.get("task", ""),
                        "output": "<file>",
                        "verification": fx.get("checks", []),
                        "risk": fx.get("risk", "medium"),
                    }
                    for i, cap in enumerate(caps)
                ],
                "approval_gate": {
                    "push_requires_approval": True,
                    "verify_sender_identity": True,
                    "valid_commands": ["approve push", "загружай"],
                },
            }
            try:
                jsonschema.validate(assignment, assignment_schema)
            except jsonschema.ValidationError as e:
                fail(f"{name}: sample assignment does not validate: {e.message}")

    print(f"   plan={fx.get('expected_plan')} risk={fx.get('risk')} "
          f"caps={caps} escalation={fx.get('expected_escalation')}")


def main() -> int:
    print("== HermesCoder regression scenarios ==")

    # Load capability mapping
    cm, err = load_yaml(TEMPLATES / "capability-mapping.yaml")
    if err:
        warn(f"cannot load capability-mapping.yaml: {err}")
        cm = None

    # Load assignment schema
    as_path = TEMPLATES / "agent-assignment.schema.json"
    assignment_schema = None
    if as_path.is_file():
        try:
            assignment_schema = json.loads(as_path.read_text(encoding="utf-8"))
        except json.JSONDecodeError as e:
            warn(f"cannot load agent-assignment schema: {e}")

    # Run each fixture
    fixtures = sorted(FIXTURES.glob("*.json"))
    if not fixtures:
        fail(f"no fixtures found in {FIXTURES}")
    for fx in fixtures:
        check_fixture(fx, cm, assignment_schema)

    print()
    for w in warnings:
        print(f"WARN: {w}")
    if errors:
        print(f"SCENARIOS FAILED: {len(errors)} error(s)")
        for e in errors:
            print(f"  - {e}")
        return 1
    print(f"SCENARIOS PASSED: {len(fixtures)} scenario(s) OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())

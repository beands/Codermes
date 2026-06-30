# Agent Loading

HermesCoder can be loaded by any AI agent or CLI that can read local files.

## Hermes

Install to:

```text
~/.hermes/skills/beandsmedia/hermescoder/
```

Load `SKILL.md`, then read references in the mandatory order listed there.

## Codex CLI

Install or copy to a Codex skill location and invoke the `hermescoder` skill for local Git coding tasks. If native skill discovery is unavailable, explicitly provide the path:

```text
~/.hermes/skills/beandsmedia/hermescoder/SKILL.md
```

## Kimi Code

Use Kimi Code first in read-only exploration mode. Load `SKILL.md`, then `references/00-workstation-gate.md` through `references/12-local-skills-compatibility.md` before assigning implementation work.

## Cursor

Use `project-bootstrap/AGENTS.md` in each repository and reference the global skill path in agent instructions.

## Claude Code

Copy `skills/hermescoder` into the configured Claude Code skill directory, or point Claude Code at the installed `SKILL.md`.

## OpenCode, Devin, Kiro And Generic Agents

Use this generic protocol:

1. Read `SKILL.md`.
2. Load reference files in the mandatory order.
3. Use templates for plan, routing, verification, security and report output.
4. Do not edit before plan mode.
5. Do not push before explicit approval.

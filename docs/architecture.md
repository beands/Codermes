# Architecture

HermesCoder is a global orchestration skill, not one large prompt. The public package name is HermesCoder, while the internal workflow remains Hermes Project Flow.

## Structure

- `SKILL.md` contains the trigger, mandatory load order and non-negotiable workflow rules.
- `references/` contains stage-specific guidance loaded only when needed.
- `templates/` contains reusable plan, routing, report and assignment formats.
- `scripts/` contains deterministic local checks used by agents.
- `project-bootstrap/AGENTS.md` gives each local repository project-specific operating rules.

## Progressive Loading

Agents should first load `SKILL.md`, then read the required reference files in the order listed there. This keeps the trigger lightweight while preserving strict workflow behavior for planning, model routing, verification, security checks and Git delivery.

## Remote Neutrality

HermesCoder works with any configured Git remote. GitHub, GitLab, Gitea, Forgejo and bare Git servers are transport targets, not project identity.

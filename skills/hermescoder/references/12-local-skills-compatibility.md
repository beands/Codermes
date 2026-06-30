# 12 — Local Skills Compatibility

## Purpose

This file documents how the global Hermes Project skill integrates the provided local skills.

## Integrated local skill: Agent Workstation Checklist

Mapped into:

- `00-workstation-gate.md`
- `01-global-rules.md`
- `08-security-and-agentic-audit.md`
- `project-bootstrap/AGENTS.md`

Key imported rules:

- separate workspace;
- git and project rules required;
- secrets never committed;
- permission matrix;
- checks with evidence;
- dangerous operations require approval;
- Definition of Done includes changed files, checks, risks and human manual review.

## Integrated local skill: Code

Mapped into:

- `02-memory-and-state.md`
- `03-task-lifecycle.md`
- `04-plan-mode.md`
- `06-execution.md`
- `07-verification.md`

Key imported rules:

- check `~/code/memory.md`;
- plan before code;
- verify everything;
- user controls high-risk execution;
- sub-agent delegation is explicit and scoped;
- do not self-modify skill files during normal operation.

## Integrated local file: criteria.md

Mapped into:

- `02-memory-and-state.md`

Key imported rules:

- save preferences only on explicit user request;
- do not save project-specific or temporary preferences;
- store only in `~/code/memory.md`.

## Integrated local file: memory-template.md

Mapped into:

- `02-memory-and-state.md`

Key imported rules:

- use `~/code/memory.md`;
- sections: Preferences, Never, Patterns;
- date update.

## Integrated local file: planning.md

Mapped into:

- `04-plan-mode.md`
- `templates/plan.template.md`

Key imported rules:

- plan when task has multiple files/components or implementation;
- every step has output and test;
- avoid vague untestable steps.

## Integrated local file: execution.md

Mapped into:

- `06-execution.md`
- `templates/state.template.md`

Key imported rules:

- execute step;
- verify it works;
- report completion;
- pause on errors/decisions/credentials/permissions;
- show progress state.

Adaptation for Hermes Project:

- The assigned task can authorize `auto_execute_selected_plan`.
- Push to the configured Git remote always remains a separate manual Telegram approval gate.

## Integrated local file: state.md

Mapped into:

- `02-memory-and-state.md`
- `templates/state.template.md`

Key imported rules:

- request labels `[R1]`;
- WIP/DONE/Q statuses;
- queue handling;
- interruptions and priority changes.

## Integrated local file: verification.md

Mapped into:

- `07-verification.md`
- `templates/verification-report.template.md`

Key imported rules:

- screenshots for UI;
- actual outputs for API;
- fix-before-send;
- sequential flow states.

## Integrated local skill: security-audit

Mapped into:

- `08-security-and-agentic-audit.md`
- `scripts/quick-security-check.sh`
- `scripts/pre-push-guard.sh`
- `templates/security-report.template.md`

Key imported rules:

- dependency audit;
- secret detection;
- `.gitignore` audit;
- OWASP checks;
- SSL/TLS disabled checks;
- agentic security: prompt injection, identity spoofing, memory poisoning, supply chain, rogue agents, data leakage, orchestration manipulation, logging and insecure agent communication.

## Compatibility rule

This global skill may reference local skills, but should not overwrite them. During normal project execution, it can only write project files inside the target repository and optional local state under `.hermes/state/`.

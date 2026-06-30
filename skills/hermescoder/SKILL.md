---
name: hermescoder
description: Free global coding and orchestration workflow for AI agents working in local Git repositories. Use when Hermes, Codex CLI, Kimi Code, Cursor, Claude Code, OpenCode, Devin, Kiro or another agent must plan, route, implement, verify, report and optionally publish coding work with explicit approval gates, model routing, security checks and Git delivery.
---

# HermesCoder

Use this skill when a user assigns a task that must be planned, implemented, checked and optionally pushed from a local Git project to its configured remote.

HermesCoder is the public global skill. The internal workflow is Hermes Project Flow. This skill does not replace specialized skills; it coordinates them and forces all CLI models and API models to follow the same project lifecycle.

## Supported Git Remotes

This skill is not tied to one Git hosting system. It works with any local Git repository and its configured remote, including GitHub, GitLab, Gitea, Forgejo or a bare Git server.

## Supported Agents

- Hermes Agent
- Codex CLI / OpenAI CLI
- Kimi Code
- Cursor
- Claude Code
- OpenCode
- Devin
- Kiro
- Other AI agents that can read `SKILL.md` and linked reference files

## Mandatory Load Order

Before editing any project files, load these references in order:

1. `references/00-workstation-gate.md`
2. `references/01-global-rules.md`
3. `references/02-memory-and-state.md`
4. `references/03-task-lifecycle.md`
5. `references/04-plan-mode.md`
6. `references/05-model-routing.md`
7. `references/06-execution.md`
8. `references/07-verification.md`
9. `references/08-security-and-agentic-audit.md`
10. `references/09-git-delivery-flow.md`
11. `references/10-telegram-reporting.md`
12. `references/11-cli-adapters.md`
13. `references/12-local-skills-compatibility.md`

Use templates from `templates/` for task intake, plans, model routing, verification, security reports, Telegram/status reports and agent assignments.

## Core Workflow

```text
TASK INTAKE
  -> WORKSTATION GATE
  -> MEMORY + STATE LOAD
  -> REPO DISCOVERY
  -> CONTEXT SCAN
  -> PLAN MODE: A/B/C/D
  -> MODEL ROUTING
  -> IMPLEMENTATION
  -> STEP VERIFICATION
  -> FIX LOOP
  -> SECURITY + AGENTIC CHECKS
  -> REPORT
  -> WAIT FOR EXPLICIT APPROVAL
  -> CREATE DATE-PREFIXED GIT BRANCH
  -> COMMIT SERIES
  -> PUSH TO CONFIGURED GIT REMOTE
  -> FINAL REPORT
```

## Non-Negotiable Rules

- Do not push to the configured Git remote before explicit Telegram/user approval.
- Do not work directly on `main`, `master`, `develop`, `production`, or `release/*`.
- Do not use one expensive/high-context model for the whole task unless the task is small or high-risk.
- Always create a plan before editing files.
- For non-trivial tasks, create multiple plans and select one.
- Every plan step must have `Output` and `Test`.
- Every changed step must be verified.
- If a check fails, fix it before final report. If impossible, report exact blocker and evidence.
- Do not read, print or commit secrets.
- Do not modify persistent memory unless the user explicitly requested saving a preference.
- Do not self-modify this skill during normal project execution.

## Main Supervisor Prompt

Use `templates/hermes-supervisor-prompt.template.md` as the top-level prompt for Hermes or another supervisor agent.

## Approval Commands

Treat only these commands as push approval:

- `approve push`
- `загружай`
- `можно пушить`
- `push to git`
- `отправить в git`
- `публикуй ветку`

Any unclear answer is not approval.

## Completion Criteria

Task is complete only when:

- workstation gate passed or blockers are reported;
- task has state id;
- memory was checked when available;
- plan exists;
- selected plan has model routing;
- implementation matches the plan;
- each plan item has evidence;
- tests, lint, build and security checks were run or absence explained;
- report was sent;
- push happened only after explicit approval;
- final Git branch has date prefix;
- final report contains branch name, commits, changed files and risks.

# Task Plan

## Task

- Request ID: `<R1>`
- Title: `<title>`
- Repository: `<repo>`
- Base branch: `<base>`
- Risk: `<low|medium|high>`
- Execution mode: `<plan_only|step_by_step|auto_execute_selected_plan>`

## Context scan

- Stack: `<stack>`
- Rules read: `<AGENTS.md/README/etc>`
- Memory read: `<yes|no|missing>`
- Existing checks: `<lint/test/build>`
- Initial git status: `<clean|dirty + notes>`
- Workstation level: `<0-4>`

## Plan variants

### Plan A — Safe incremental

| Step | Owner | Mode | Action | Output | Test | Risk |
|---|---|---|---|---|---|---|
| P1 | kimi-explore | read-only | ... | ... | ... | low |

### Plan B — Parallel multi-agent

| Step | Owner | Worktree | Action | Output | Test | Merge notes |
|---|---|---|---|---|---|---|
| P1 | ... | ... | ... | ... | ... | ... |

### Plan C — Minimal patch

| Step | Owner | Mode | Action | Output | Test | Risk |
|---|---|---|---|---|---|---|
| P1 | ... | ... | ... | ... | ... | ... |

### Plan D — Security-first

| Step | Owner | Mode | Action | Output | Test | Risk |
|---|---|---|---|---|---|---|
| P1 | shell-cli | command | scan secrets/security | security report | quick-security-check | high |

## Selected plan

- Selected: `<A|B|C|D>`
- Reason: `<why>`
- Rollback: `<how to revert>`

## Final selected implementation steps

| ID | Owner | Mode | Action | Expected output | Verification |
|---|---|---|---|---|---|
| P1 | ... | ... | ... | ... | ... |

## Model routing JSON

Use `agent-assignment.schema.json`.

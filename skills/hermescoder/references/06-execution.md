# 06 — Execution

## Purpose

Execute multi-step implementations safely, visibly and with verification.

Based on local `execution.md`.

## Execution modes

### `plan_only`

Use when user asks only for a plan, audit or prompt.

Allowed:

- inspect files;
- create plan;
- no edits.

### `step_by_step`

Use when risk is high or user wants manual control.

Flow:

1. execute one step;
2. verify;
3. report state;
4. wait for user approval for next step.

### `auto_execute_selected_plan`

Default for Hermes Project tasks when user assigns implementation.

Flow:

1. create selected plan;
2. execute approved task scope;
3. pause only on blockers, destructive actions, credentials, scope changes or repeated failures;
4. verify all steps;
5. report to Telegram;
6. wait before push.

## Progress tracking

Show or record:

```markdown
- [DONE] P1 Repo scan
- [WIP] P2 Backend change
- [ ] P3 Tests
- [ ] P4 Security check
- [ ] P5 Telegram report
- [WAIT] Push approval
```

## Before editing

Required:

```bash
git status --short
git branch --show-current
```

If working tree is dirty:

- identify user changes;
- do not overwrite;
- isolate edits or ask/report if conflict.

## Working branch/worktree

Before write operations:

```bash
git switch -c work/<YYYYMMDD>-<task-slug>
```

Or for parallel work:

```bash
git worktree add ../worktrees/<task-id>-backend -b work/<YYYYMMDD>-<task-slug>-backend
```

Local work branches are allowed. Remote push is not allowed until Telegram approval.

## Implementation rules

- Implement one plan item at a time.
- Keep changes minimal and related.
- Preserve user changes.
- Do not add dependencies without plan justification.
- Do not rewrite large files unless required.
- Do not modify generated files unless they are intended outputs.
- After each step:
  - inspect diff;
  - run targeted check;
  - update state.

## Pause and ask/report

Pause when:

- destructive command is needed;
- credentials/permissions are missing;
- task requires production access;
- plan scope changes;
- new architectural decision is needed;
- checks fail twice;
- files outside expected scope change;
- another user request changes priority.

## Error handling

If an error occurs:

1. capture exact command and output;
2. classify as config, dependency, code, test, permission or unknown;
3. try root-cause fix if inside selected plan;
4. rerun failed check;
5. if still failing twice, report blocker and options.

## Do not claim completion

Never say "done" unless:

- files were changed as planned;
- evidence exists;
- checks were run or skipped with reason;
- risks are listed.

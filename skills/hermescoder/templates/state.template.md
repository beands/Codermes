# Hermes Task State

## Header

- Request ID: `<R1>`
- Task: `<title>`
- Repo: `<repo>`
- Base branch: `<branch>`
- Local work branch: `<work/YYYYMMDD-slug>`
- Final Git branch: `<pending>`
- Execution mode: `<mode>`
- Push approval: `not_approved`

## Queue

```text
[R1] [WIP] <title>
```

## Progress

```markdown
- [DONE] P1 Context scan
- [WIP] P2 Implementation
- [ ] P3 Verification
- [ ] P4 Security check
- [WAIT] Push approval
```

## Assignments

| ID | Owner | Mode | Status | Notes |
|---|---|---|---|---|
| P1 | kimi-explore | read-only | done | ... |

## Changed files

```text
<git diff --name-status>
```

## Checks

| Check | Result | Evidence |
|---|---|---|
| git diff --check | ... | ... |

## Blockers

- `<none|blocker>`

## Next action

`<next step>`

# Verification Report

## Summary

- Request ID: `<R1>`
- Task: `<title>`
- Repo: `<repo>`
- Branch: `<branch>`
- Status: `<success|success_with_skipped_checks|blocked|failed>`

## Plan item verification

| ID | Requirement | Output | Test | Result | Evidence |
|---|---|---|---|---|---|
| P1 | ... | ... | `...` | ✅/❌/SKIPPED | ... |

## Changed files

```text
<git diff --name-status>
```

## Checks

| Check | Command | Result | Evidence |
|---|---|---|---|
| Git diff check | `git diff --check` | ... | ... |
| Lint | `<cmd>` | ... | ... |
| Tests | `<cmd>` | ... | ... |
| Build | `<cmd>` | ... | ... |
| Security | `<cmd>` | ... | ... |

## UI evidence

- `<screenshot/caption or not applicable>`

## API evidence

```text
<actual request/response or not applicable>
```

## Skipped checks

| Check | Reason | Risk | Manual recommendation |
|---|---|---|---|
| ... | ... | ... | ... |

## Risks

- `<risk or none>`

## Push status

- Pushed to configured Git remote: `no`
- Waiting for approval command: `загружай` / `approve push`

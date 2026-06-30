# Security Report

## Summary

- Request ID: `<R1>`
- Repo: `<repo>`
- Risk level: `<low|medium|high>`
- Push recommendation: `<allow|block>`

## Traditional checks

| Check | Command | Result | Notes |
|---|---|---|---|
| Secrets in diff | `git diff | grep ...` | ... | ... |
| Tracked sensitive files | `git ls-files ...` | ... | ... |
| Dependency audit | `<npm audit/pip-audit/etc>` | ... | ... |
| OWASP quick scan | `<grep patterns>` | ... | ... |

## Agentic checks

| ASI | Check | Result | Notes |
|---|---|---|---|
| ASI01 | Prompt/goal hijack | ... | ... |
| ASI02 | Tool misuse | ... | ... |
| ASI03 | Identity abuse | ... | ... |
| ASI04 | Memory poisoning | ... | ... |
| ASI05 | Supply chain | ... | ... |
| ASI06 | Rogue agents | ... | ... |
| ASI07 | Data leakage | ... | ... |
| ASI08 | Orchestration manipulation | ... | ... |
| ASI09 | Logging | ... | ... |
| ASI10 | Agent communication | ... | ... |

## Findings

- `<finding>`

## Blockers

- `<blocker or none>`

## Required before push

- `<action or none>`

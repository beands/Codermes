# 00 — Workstation Gate

## Purpose

Before Hermes gives any CLI model write access to a local Git project, the workspace must pass a minimal readiness and safety check.

This file is based on the local `Agent Workstation Checklist` skill.

## Readiness levels

| Level | Status | Allowed actions |
|---|---|---|
| 0 | Not ready | Read docs only, ask/report blockers |
| 1 | Basic | Read project, propose plan, local drafts |
| 2 | Working | Write in isolated branch/worktree and run checks |
| 3 | Advanced | Issue tracker, PR/branch flow, browser/test accounts |
| 4 | Autonomous | Repeated/scheduled tasks with logs and limits |

Required level for this skill:

- normal implementation: **Level 2+**
- recurring/cron/background tasks: **Level 4**
- production/deploy/payment actions: manual approval, even on Level 4

## Mandatory checks before work

Run or inspect:

```bash
pwd
git rev-parse --is-inside-work-tree
git status --short
git branch --show-current
git remote -v
find . -maxdepth 2 -type f \( -name 'AGENTS.md' -o -name 'README.md' -o -name '.gitignore' -o -name 'package.json' -o -name 'pyproject.toml' -o -name 'pubspec.yaml' -o -name 'go.mod' \)
```

## Required project files

At minimum, the repo should have:

- `.git/`
- `AGENTS.md` or equivalent project rules
- `README.md` or docs with project purpose
- known commands for install/dev/test/lint/build, or a clear statement that they are absent
- `.gitignore` protecting `.env`, keys, dumps and local artifacts

If `AGENTS.md` is missing, use `project-bootstrap/AGENTS.md` as recommended content, but do not add it automatically unless the task allows project-rule changes.

## Permission matrix

| Tool | Read | Write | Delete | Deploy | Approval |
|---|---:|---:|---:|---:|---|
| Project files | yes | yes in task scope | restricted | no | mass changes |
| Git | yes | branch/commit | no | push after approval | force/merge |
| Shell | yes | safe commands | no destructive | no | destructive commands |
| Browser | yes | test accounts only | no | no | publishing |
| Git remote / hosting | yes | branch push | no | no | always before push |
| Production | restricted | no | no | manual only | always |

## Stop conditions

Stop and report if:

- repository is not a git repo;
- current branch is protected and cannot create safe working branch/worktree;
- `.env`, private keys or production credentials appear staged;
- task requires production access and no explicit approval exists;
- required credentials are missing;
- destructive command is needed;
- tests/checks fail twice and root cause is unclear.

## Minimum workstation result

The agent can:

- explain project structure;
- create or use an isolated branch/worktree;
- run at least one deterministic check;
- know what actions require approval;
- restore task state after restart.

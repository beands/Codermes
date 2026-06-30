# Usage

Use HermesCoder when an AI agent receives a coding task inside a local Git repository.

## Workflow

```text
TASK INTAKE
-> WORKSTATION GATE
-> MEMORY + STATE LOAD
-> REPO DISCOVERY
-> CONTEXT SCAN
-> PLAN MODE
-> MODEL ROUTING
-> IMPLEMENTATION
-> STEP VERIFICATION
-> FIX LOOP
-> SECURITY + AGENTIC CHECKS
-> REPORT
-> WAIT FOR APPROVAL
-> DATE-PREFIXED GIT BRANCH
-> COMMIT SERIES
-> PUSH TO CONFIGURED GIT REMOTE
-> FINAL REPORT
```

## Project Bootstrap

Copy `project-bootstrap/AGENTS.md` into each local repository and fill in project commands:

```bash
cp project-bootstrap/AGENTS.md /path/to/project/AGENTS.md
```

Agents should read the project `AGENTS.md` before editing files.

## Push Approval

Pushing is blocked until explicit approval. Valid commands are listed in `SKILL.md` and `project-bootstrap/AGENTS.md`.

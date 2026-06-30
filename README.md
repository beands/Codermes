# HermesCoder

![HermesCoder AI Code](hermesaicode.png)

HermesCoder is a free global coding and orchestration skill for AI agents working in local Git projects. It standardizes how Hermes, Codex CLI, Kimi Code, Cursor, Claude Code, OpenCode, Devin, Kiro and other agents plan, route, implement, verify and publish work.

HermesCoder is not tied to Gitea. Gitea is only one supported Git remote alongside GitHub, GitLab, Forgejo and bare Git servers.

## What It Solves

AI coding agents often jump straight into edits, use one model for every task, skip evidence, or push changes before approval. HermesCoder turns a local repository task into a disciplined workflow:

```text
TASK INTAKE
-> WORKSTATION GATE
-> MEMORY + STATE LOAD
-> REPO DISCOVERY
-> CONTEXT SCAN
-> PLAN MODE
-> MODEL ROUTING
-> IMPLEMENTATION
-> VERIFICATION
-> SECURITY CHECKS
-> APPROVAL
-> DATE-PREFIXED GIT BRANCH
-> COMMIT SERIES
-> PUSH TO CONFIGURED REMOTE
-> FINAL REPORT
```

## Core Skill

The installable skill lives at:

```text
skills/hermescoder/
```

The internal workflow is called Hermes Project Flow. The public package and skill identity are HermesCoder.

## Supported Agents And CLIs

- Hermes Agent
- Codex CLI / OpenAI CLI
- Kimi Code
- Cursor
- Claude Code
- OpenCode
- Devin
- Kiro
- Other agents that can read a `SKILL.md` file and linked references

## Supported Git Remotes

- GitHub
- GitLab
- Gitea
- Forgejo
- Bare Git server

## Install

From a cloned repository:

```bash
bash verify.sh
bash install.sh
```

Default install path:

```text
~/.hermes/skills/beandsmedia/hermescoder/
```

On Windows PowerShell:

```powershell
.\install.ps1
```

## Add To A Local Project

Copy the project bootstrap file into a local Git repository:

```bash
cp project-bootstrap/AGENTS.md /path/to/project/AGENTS.md
```

Then ask your agent to use HermesCoder before editing that project.

## Verify

Run:

```bash
bash verify.sh
python -m json.tool manifest.json
```

The verification script checks required files, manifest validity, archive checksum, old forbidden names, required references, required templates and basic script structure.

## Approval Policy

HermesCoder requires explicit approval before pushing to any configured Git remote. Short answers such as `ok`, `yes` or `looks good` are not push approval.

Valid push approval commands are:

- `approve push`
- `загружай`
- `можно пушить`
- `push to git`
- `отправить в git`
- `публикуй ветку`

## Documentation

- [Architecture](docs/architecture.md)
- [Installation](docs/installation.md)
- [Usage](docs/usage.md)
- [Model routing](docs/model-routing.md)
- [Agent loading](docs/agent-loading.md)
- [Security and verification](docs/security-and-verification.md)

## Repository Layout

```text
.
├── README.md
├── manifest.json
├── install.sh
├── install.ps1
├── verify.sh
├── dist/
├── docs/
├── project-bootstrap/
│   └── AGENTS.md
└── skills/
    └── hermescoder/
        ├── SKILL.md
        ├── references/
        ├── templates/
        ├── scripts/
        └── local-skill-notes/
```

## Author

BeAnds Media
https://beands-media.ru

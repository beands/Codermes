# 11 — CLI Adapters

## Purpose

Normalize how Hermes calls capabilities (explorer, coder, complex_coder, cheap_api, strong_reviewer, shell). Конкретные CLI ниже — примеры адаптеров; сопоставление capability → agent берётся из `templates/capability-mapping.yaml`.

## General adapter rules

- Inputs to sub-agents must be scoped.
- Do not include secrets.
- Do not paste huge repo context if file paths and shell commands can locate it.
- Ask read-only agents to return structured summaries.
- Ask write agents to modify only assigned files.
- Every sub-agent output must include changed files, checks and risks.
- Используй capability в prompt («You are the explorer agent...»), а не захардкоженное имя CLI — так один prompt работает с любой средой.

## Kimi Code Explore

Capability: `explorer` (default adapter). Заменяется любым read-only агентом из mapping.

Mode: read-only.

Use for fast project analysis.

Prompt:

```text
You are Kimi Code Explore in read-only mode.

Task: analyze this local repository for the Hermes task below.
Do not edit files.
Return:
1. project stack;
2. important folders;
3. relevant files for the task;
4. likely tests/checks;
5. risks and unknowns;
6. suggested implementation steps.

User task:
<task>
```

Recommended commands:

```bash
kimi --print "<prompt>"
```

## Kimi Code Coder

Capability: `coder` (default adapter).

Mode: write for low/medium-risk edits.

Prompt:

```text
You are Kimi Code Coder.

Implement only assigned step <P-ID>.
Do not touch unrelated files.
Do not change secrets, production config or migrations.
After editing, return:
- changed files;
- diff summary;
- command(s) to verify;
- risks.

Assigned step:
<step>
```

## Codex / OpenAI CLI

Capability: `complex_coder` (default adapter). Также покрывает `coder` и `strong_reviewer` как fallback.

Mode: complex implementation, fix-loop, review.

Prompt:

```text
You are Codex CLI working inside a git repository.

Follow AGENTS.md and Hermes plan.
Implement only assigned step <P-ID>.
Keep the diff minimal.
Run or specify targeted checks.
If checks fail, diagnose root cause and patch only related files.
Return changed files, checks, failures and risks.

Assigned step:
<step>
```

Use Codex for:

- backend logic;
- refactors;
- auth/security;
- complex tests;
- failing checks.

## Cheap API model

Capability: `cheap_api` (default adapter).

Use for structured text/data only.

Prompt:

```text
Normalize the following into the requested template.
Do not invent facts.
Return valid Markdown/YAML/JSON only.

Input:
<data>
```

## Strong API model

Capability: `strong_reviewer` (default adapter).

Use for high-risk review.

Prompt:

```text
Review this plan/diff for architecture, security, data loss, auth, payment, agentic and regression risks.
Return:
1. blocking issues;
2. high risks;
3. medium risks;
4. required checks;
5. push recommendation: allow/block.

Input:
<plan or diff>
```

## Shell adapter

Use shell for deterministic facts:

```bash
git status --short
git branch --show-current
git remote -v
git diff --stat
git diff --check
rg "TODO|FIXME|console.log|debugger" src || true
```

## Output contract for all agents

```yaml
agent: <name>
step_id: <P-ID>
status: success|blocked|failed
changed_files:
  - <path>
checks:
  - command: <cmd>
    result: passed|failed|skipped
    evidence: <summary>
risks:
  - <risk>
next:
  - <recommendation>
```

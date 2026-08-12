# 02 — Memory and State

## Purpose

Use memory for stable user preferences and state for current task progress. Do not mix them.

Based on local `Code`, `criteria.md`, `memory-template.md` and `state.md`.

## Memory path

```bash
~/code/memory.md
```

Create on first use only if memory is needed:

```bash
mkdir -p ~/code
touch ~/code/memory.md
```

## Read memory

At task start:

```bash
test -f ~/code/memory.md && sed -n '1,220p' ~/code/memory.md || true
```

Read only user-provided preferences and workflow patterns.

## Save memory only on explicit request

Save only when user says phrases like:

- "Запомни..."
- "Всегда делай..."
- "Сохрани это предпочтение..."
- "Не забывай..."
- "Never do X again"

Do not save:

- one-off requirements;
- project-specific details;
- temporary task state;
- ticket numbers;
- PR/branch names;
- private data;
- secrets;
- assumptions.

## Memory format

```markdown
# Code Memory

## Preferences
- <stable preference>

## Never
- <thing to avoid>

## Patterns
- <pattern>: <context>

---
Last updated: YYYY-MM-DD
```

## State tracking

Every user request gets an id:

```text
[R1] Build login page
[R2] Add dark mode
[R3] Fix header alignment
```

Visible status:

```text
[R1] [DONE] Done
[R2] [WIP] In progress
[R3] [Q] Queued
```

## Task state file

For long tasks, create a local non-committed state file:

```bash
mkdir -p .hermes/state
```

Recommended file:

```text
.hermes/state/<YYYYMMDD>-<task-slug>.md
```

Add `.hermes/state/` to `.git/info/exclude` if needed, not necessarily to repo `.gitignore`.

## Task journal (отдельно от state)

State — текущий снимок задачи (перезаписывается). **Journal** — append-only аудит-след в `.hermes/history/<YYYYMMDD>-<task-slug>.jsonl` (см. `references/13-task-journal-and-resume.md`). Не путай: state отвечает «где мы сейчас», journal — «что мы делали». Journal включён по умолчанию через `.hermes/config.yaml` → `journal_enabled: true`.

Для resume после перезапуска агент читает именно journal, не state.

## Interruption handling

| Situation | Action |
|---|---|
| New unrelated task | Add to queue and ask priority if needed |
| New task affects current work | Pause, explain impact, ask how to proceed |
| User says stop/wait | Stop immediately |
| User changes requirements | Summarize impact and update plan |
| Error appears | Report, diagnose, fix if within approved plan |

## State must include

- task id;
- repo;
- base branch;
- selected plan;
- current step;
- assigned model/CLI;
- changed files;
- checks and results;
- blockers;
- approval status.

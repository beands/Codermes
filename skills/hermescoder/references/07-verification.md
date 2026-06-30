# 07 — Verification

## Purpose

Every implementation must be verified with evidence, not trust.

Based on local `verification.md`.

## Verification levels

| Level | Use when | Evidence |
|---|---|---|
| V0 | Docs/prompts only | diff + markdown validation/manual review |
| V1 | Simple code | targeted test/lint/typecheck |
| V2 | UI/API | screenshots or actual API output |
| V3 | Backend/db/auth | tests + negative cases + security scan |
| V4 | Agentic workflow | agentic security audit + approval gate test |

## Universal checks

Run when possible:

```bash
git diff --check
git status --short
git diff --stat
```

## Project checks by stack

### Node.js / React / Next / Nest

```bash
npm run lint
npm run typecheck
npm test
npm run build
```

Use only commands that exist in `package.json`.

### Python

```bash
pytest
ruff check .
python -m compileall .
```

### Flutter

```bash
flutter analyze
flutter test
flutter build apk --debug
```

### Generic

```bash
rg "TODO|FIXME|console.log|debugger" src || true
```

## UI verification

If UI is changed:

- wait for full page load;
- capture/review screenshot before sending;
- split long pages into 3-5 sections;
- caption key states: `Hero`, `Form`, `Loading`, `Error`, `Success`, `Footer`;
- fix visual bugs before reporting.

Do not send "I noticed a bug and will fix it" as final. Fix first or mark blocker.

## API verification

Show actual output, not only "works":

```text
GET /api/users -> 200 {"id":1,"name":"test"}
POST /api/login invalid -> 401 {"error":"..."}
```

Check both success and error scenarios.

## Plan item verification table

Use after each step:

| ID | Requirement | Output | Test | Result | Evidence |
|---|---|---|---|---|---|
| P1 | ... | ... | `npm test` | ✅ | passed |
| P2 | ... | ... | screenshot | ✅ | `screens/hero.png` |

## Fix-before-send rule

If verification shows a problem:

1. fix code;
2. rerun check;
3. re-review evidence;
4. only then report success.

## Skipped checks

Allowed only with clear reason:

- command missing;
- dependency missing;
- environment unavailable;
- credentials required;
- check would be destructive.

Template:

```text
Skipped: npm run build
Reason: no build script in package.json
Risk: medium
Recommended manual check: run project-specific build in CI
```

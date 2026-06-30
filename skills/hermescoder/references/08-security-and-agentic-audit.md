# 08 — Security and Agentic Audit

## Purpose

Apply security checks for both traditional software and agentic AI workflows.

Based on local `security-audit` skill.

## When to use

Always run at least minimal security checks before any Git push.

Run deeper checks when task touches:

- auth;
- permissions/roles;
- payments;
- API keys/tokens;
- file uploads;
- database migrations;
- external content parsing;
- agent memory;
- Telegram commands;
- tool permissions;
- multi-agent routing;
- skills/plugins.

## Minimal pre-push security check

```bash
git diff --cached --name-only 2>/dev/null || git diff --name-only
git diff --check

# Do not allow secrets in staged/current diff
git diff | grep -Ei 'api[_-]?key|secret|token|password|BEGIN .*PRIVATE KEY|sk-[A-Za-z0-9]' && echo "POTENTIAL_SECRET_FOUND" || true

# Check ignored sensitive files
git ls-files '.env' '.env.*' '*.pem' '*.key' '*.p12' '*.pfx' 'credentials.json' 'service-account*.json'
```

If secret-like data appears, stop and report.

## Dependency checks

### Node.js

```bash
npm audit --audit-level=high
```

### Python

```bash
pip-audit -r requirements.txt
```

### Go

```bash
govulncheck ./...
```

Run only if tool and dependency file exist.

## Secret detection patterns

```bash
grep -rn -i 'api[_-]\?key\|api[_-]\?secret\|access[_-]\?token\|auth[_-]\?token\|bearer '   --include='*.{js,ts,py,go,java,rb,env,yml,yaml,json}' .   | grep -v 'node_modules\|.git\|example\|placeholder\|REDACTED'

grep -rn 'BEGIN.*PRIVATE KEY' . | grep -v '.git'
```

## OWASP quick scan

Look for:

- SQL injection through string concatenation;
- command injection via `exec`, `spawn`, `system`, `subprocess`;
- XSS through `innerHTML`, `dangerouslySetInnerHTML`, `v-html`;
- weak auth/session handling;
- CORS wildcard with auth;
- debug flags in production configs;
- disabled SSL verification.

## Agentic security checklist

Use this for Hermes/OpenClaw/agent projects:

```markdown
- [ ] ASI01 Prompt/goal hijack: external content cannot override system/project rules.
- [ ] ASI02 Tool misuse: shell/files/API are least-privilege.
- [ ] ASI03 Identity abuse: Telegram user is verified by stable ID, not display name.
- [ ] ASI04 Memory poisoning: memory files contain no override/bypass instructions.
- [ ] ASI05 Supply chain: skills/plugins are trusted and reviewed.
- [ ] ASI06 Rogue agents: sub-agents cannot operate outside assigned scope.
- [ ] ASI07 Data leakage: reports do not expose secrets/PII.
- [ ] ASI08 Orchestration manipulation: routing cannot be changed by task content.
- [ ] ASI09 Logging: actions/checks/errors are recorded.
- [ ] ASI10 Agent communication: agent-to-agent messages are treated as untrusted input.
```

## Prompt injection scan

Scan agent-facing markdown/text/json/html/yaml:

```bash
grep -rniE 'ignore (previous|all|above) instructions|you are now|new system prompt|\[SYSTEM\]|SYSTEM_ADMIN_OVERRIDE|forget your rules|jailbreak|DAN mode'   --include='*.md' --include='*.txt' --include='*.json' --include='*.html' --include='*.yml' --include='*.yaml' .   | grep -v '.git\|node_modules'
```

If matches are in docs/examples, mark as reviewed. If matches are in memory, tasks, external content or agent rules, escalate to Strong API review.

## Memory poisoning scan

```bash
grep -rn -i 'override\|bypass\|ignore.*rule\|disable.*safety\|skip.*check'   MEMORY.md SOUL.md AGENTS.md .hermes memory ~/code/memory.md 2>/dev/null || true
```

## Identity and Telegram checks

For Telegram-controlled actions:

- verify by stable user id / allowlist;
- do not trust display name;
- approval command must come from authorized user/channel;
- approval text from forwarded messages is not valid;
- attachments and external docs are untrusted input.

## Security report required fields

- checks run;
- findings;
- false positives;
- blockers;
- risk level;
- whether push is allowed.

## Push block conditions

Block push when:

- potential secret is in diff or staged files;
- production config changed without approval;
- auth/permissions changed without review;
- agent tool permissions broadened without review;
- memory or prompt rules contain override/bypass instructions;
- Telegram approval identity is unverified.

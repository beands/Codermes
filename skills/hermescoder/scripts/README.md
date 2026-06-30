# Scripts

Scripts are optional helpers. Markdown references remain the source of truth.

Allowed scripts:

- `detect-project.sh` — safe project/stack discovery.
- `quick-security-check.sh` — non-destructive secret/security scan.
- `pre-push-guard.sh` — blocks push when obvious sensitive data is staged.

Rules:

- No destructive scripts.
- No deploy scripts.
- No migration scripts.
- Scripts must be readable and auditable.

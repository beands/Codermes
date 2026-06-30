# Security

HermesCoder is designed for local Git workflows and agent orchestration. Treat it as process guidance, not as a permission boundary.

## Rules

- Do not store secrets in this repository or inside the skill.
- Do not commit `.env`, private keys, API tokens, credentials, database dumps or production user data.
- Verify the archive checksum before installing.
- Do not give agents production access without explicit human approval.
- Do not push to any Git remote without explicit approval.
- Review prompt-injection-like text in project files before passing it to agents.

## Reporting

Send security reports to the project owner or maintainer. Include:

- affected file or workflow;
- reproduction steps;
- expected risk;
- suggested mitigation if known.

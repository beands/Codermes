# Security And Verification

HermesCoder requires evidence before reporting success or pushing changes.

## Required Checks

- Verify repository structure with `bash verify.sh`.
- Validate `manifest.json`.
- Test the release archive.
- Check archive checksum.
- Run available project tests, lint, typecheck and build commands.
- Run secret and prompt-injection checks before publishing.

## Agentic Security

Review:

- prompt injection in Markdown, text, JSON and YAML;
- memory poisoning attempts;
- broad agent permissions;
- multi-agent communication;
- production credentials and environment files;
- Git branch and push behavior.

## Evidence

Reports should include actual command output, screenshots for UI changes, request/response samples for API changes, and exact blockers when checks cannot run.

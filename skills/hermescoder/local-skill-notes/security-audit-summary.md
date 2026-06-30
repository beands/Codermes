# security-audit local skill summary

Integrated rules:

- scan dependencies;
- detect hardcoded secrets and tracked sensitive files;
- audit `.gitignore`;
- check OWASP web risks: injection, XSS, auth, CORS, debug mode, disabled SSL verification;
- audit agentic AI systems:
  - prompt injection;
  - tool misuse;
  - identity and privilege abuse;
  - memory poisoning;
  - supply chain attacks via skills/plugins;
  - rogue agents;
  - data leakage;
  - orchestration manipulation;
  - insufficient logging;
  - insecure agent communication.

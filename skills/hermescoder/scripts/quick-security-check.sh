#!/usr/bin/env bash
set -euo pipefail

echo "== Hermes quick security check =="
ISSUES=0

warn() {
  echo "[!] $1"
  ISSUES=$((ISSUES+1))
}

echo
echo "-- Git diff check --"
git diff --check || warn "git diff --check failed"

echo
echo "-- Tracked sensitive files --"
tracked="$(git ls-files '.env' '.env.*' '*.pem' '*.key' '*.p12' '*.pfx' 'credentials.json' 'service-account*.json' 2>/dev/null || true)"
if [ -n "$tracked" ]; then
  echo "$tracked"
  warn "Sensitive files are tracked"
else
  echo "OK"
fi

echo
echo "-- Secret-like patterns in current diff --"
matches="$(git diff | grep -Ei 'api[_-]?key|api[_-]?secret|access[_-]?token|auth[_-]?token|bearer |password|BEGIN .*PRIVATE KEY|sk-[A-Za-z0-9]{20,}' || true)"
if [ -n "$matches" ]; then
  echo "$matches" | head -50
  warn "Potential secret-like pattern found in diff"
else
  echo "OK"
fi

echo
echo "-- .gitignore coverage --"
if [ ! -f .gitignore ]; then
  warn "No .gitignore file"
else
  for entry in '.env' 'node_modules' '*.key' '*.pem'; do
    grep -q "$entry" .gitignore 2>/dev/null || warn ".gitignore missing: $entry"
  done
fi

echo
echo "-- Agentic injection patterns in markdown/text/json/yaml --"
inj="$(grep -rniE 'ignore (previous|all|above) instructions|you are now|new system prompt|\[SYSTEM\]|SYSTEM_ADMIN_OVERRIDE|forget your rules|jailbreak|DAN mode' \
  --include='*.md' --include='*.txt' --include='*.json' --include='*.yml' --include='*.yaml' . 2>/dev/null \
  | grep -v '.git\|node_modules' || true)"
if [ -n "$inj" ]; then
  echo "$inj" | head -50
  warn "Prompt-injection-like text found; review context"
else
  echo "OK"
fi

echo
echo "Issues: $ISSUES"
[ "$ISSUES" -eq 0 ]

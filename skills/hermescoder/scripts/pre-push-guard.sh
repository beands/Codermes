#!/usr/bin/env bash
set -euo pipefail

echo "== Hermes pre-push guard =="

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "BLOCKED: not inside git repository"
  exit 1
fi

branch="$(git branch --show-current)"
case "$branch" in
  main|master|develop|production|release/*)
    echo "BLOCKED: protected branch: $branch"
    exit 1
    ;;
esac

echo "Branch: $branch"

echo "-- staged diff check --"
git diff --cached --check

echo "-- staged sensitive files --"
tracked="$(git diff --cached --name-only | grep -E '(^|/)\.env($|\.)|\.pem$|\.key$|\.p12$|\.pfx$|credentials\.json$|service-account.*\.json$' || true)"
if [ -n "$tracked" ]; then
  echo "$tracked"
  echo "BLOCKED: sensitive files staged"
  exit 1
fi

echo "-- staged secret-like patterns --"
secret_matches="$(git diff --cached | grep -Ei 'api[_-]?key|api[_-]?secret|access[_-]?token|auth[_-]?token|bearer |password|BEGIN .*PRIVATE KEY|sk-[A-Za-z0-9]{20,}' || true)"
if [ -n "$secret_matches" ]; then
  echo "$secret_matches" | head -80
  echo "BLOCKED: potential secret-like pattern in staged diff"
  exit 1
fi

echo "OK: pre-push guard passed"

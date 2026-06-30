#!/usr/bin/env bash
set -euo pipefail

echo "== Hermes project detection =="
echo "PWD: $(pwd)"
echo

if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "Git: yes"
  echo "Root: $(git rev-parse --show-toplevel)"
  echo "Branch: $(git branch --show-current)"
  echo "Status:"
  git status --short
  echo "Remotes:"
  git remote -v || true
else
  echo "Git: no"
  exit 1
fi

echo
echo "Project files:"
find . -maxdepth 3 -type f \( \
  -name 'AGENTS.md' -o \
  -name 'README.md' -o \
  -name 'package.json' -o \
  -name 'pyproject.toml' -o \
  -name 'requirements.txt' -o \
  -name 'go.mod' -o \
  -name 'pubspec.yaml' -o \
  -name 'composer.json' -o \
  -name 'Makefile' \
\) | sort

echo
echo "Likely stack:"
[ -f package.json ] && echo "- Node.js"
[ -f pyproject.toml ] || [ -f requirements.txt ] && echo "- Python"
[ -f go.mod ] && echo "- Go"
[ -f pubspec.yaml ] && echo "- Flutter/Dart"
[ -f composer.json ] && echo "- PHP"

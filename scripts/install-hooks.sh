#!/bin/sh
set -eu

repo_root=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [ -z "$repo_root" ]; then
  echo "Run this script from inside the LocalRead git repository." >&2
  exit 1
fi

cd "$repo_root"
chmod +x .githooks/pre-commit .githooks/post-commit scripts/*.sh
git config core.hooksPath .githooks
echo "Git hooks installed from .githooks"

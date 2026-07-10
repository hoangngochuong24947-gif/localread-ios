#!/bin/sh
set -eu

repo_root=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [ -z "$repo_root" ]; then
  echo "Run this script from inside the LocalRead git repository." >&2
  exit 1
fi
cd "$repo_root"

if [ -n "$(git status --porcelain)" ]; then
  echo "The worktree has uncommitted changes. Commit or stash them before restoring." >&2
  exit 1
fi

tag=${1:-}
if [ -z "$tag" ]; then
  echo "Available checkpoints:"
  git tag --list 'checkpoint/*' --sort=-creatordate | head -n 20
  echo
  printf "Checkpoint tag: "
  read -r tag
fi

if ! git rev-parse -q --verify "refs/tags/$tag" >/dev/null; then
  echo "Unknown checkpoint: $tag" >&2
  exit 1
fi

safe_name=$(printf '%s' "$tag" | tr '/:' '--')
branch="restore/${safe_name}"
if git show-ref --verify --quiet "refs/heads/$branch"; then
  branch="${branch}-$(date -u +%Y%m%dT%H%M%SZ)"
fi

git switch -c "$branch" "$tag"
echo "Restored checkpoint on new branch: $branch"

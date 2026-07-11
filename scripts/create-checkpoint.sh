#!/bin/sh
set -eu

repo_root=$(git rev-parse --show-toplevel 2>/dev/null || true)
if [ -z "$repo_root" ]; then
  echo "Run this script from inside the LocalRead git repository." >&2
  exit 1
fi
cd "$repo_root"

purpose=${1:-}
case "$purpose" in
  ''|*[!A-Za-z0-9._-]*)
    echo "Usage: $0 <short-purpose>" >&2
    exit 1
    ;;
esac

if [ -n "$(git status --porcelain)" ]; then
  echo "The worktree is not clean. Commit changes before creating a checkpoint." >&2
  exit 1
fi

upstream=$(git rev-parse --abbrev-ref --symbolic-full-name '@{upstream}' 2>/dev/null || true)
if [ -z "$upstream" ] || [ "$(git rev-parse HEAD)" != "$(git rev-parse "$upstream")" ]; then
  echo "Push the current commit to its upstream branch before creating a checkpoint." >&2
  exit 1
fi

./scripts/verify.sh

sha=$(git rev-parse --short=7 HEAD)
stamp=$(date -u +%Y%m%dT%H%M%SZ)
tag="checkpoint/${purpose}/${stamp}-${sha}"

git tag -a "$tag" -m "Verified checkpoint: $purpose at $sha"
git push origin "$tag"
echo "Created and pushed checkpoint: $tag"

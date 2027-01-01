#!/usr/bin/env bash
# Rebase our Chinese localization branch onto a newer official Decepticon version.
#
# Usage:
#   scripts/zh-update-base.sh [target-ref]
#
# target-ref defaults to origin/release/2.2.x. You can also pass an official tag
# such as v2.2.3. Run this from the localization branch with a clean worktree;
# if a rebase conflict occurs, resolve it and run `git rebase --continue`.
set -euo pipefail

target="${1:-origin/release/2.2.x}"

if ! git diff --quiet || ! git diff --cached --quiet; then
  echo "working tree is not clean; commit or stash changes first" >&2
  exit 1
fi

case "$target" in
  origin/*)
    branch="${target#origin/}"
    git fetch origin "${branch}:refs/remotes/origin/${branch}"
    resolved="origin/${branch}"
    ;;
  v*)
    git fetch origin "refs/tags/${target}:refs/tags/${target}"
    resolved="${target}"
    ;;
  *)
    resolved="$target"
    ;;
esac

base="$(git merge-base HEAD "$resolved")"
if [ "$base" = "$(git rev-parse "$resolved")" ]; then
  echo "already based on ${resolved} (${base})"
  exit 0
fi

echo "rebasing $(git branch --show-current) from ${base} onto ${resolved}"
git rebase --onto "$resolved" "$base"
echo "done: $(git log --oneline -1)"

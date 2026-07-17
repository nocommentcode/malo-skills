#!/usr/bin/env bash
# open-sesame: open VS Code on an existing worktree. Creates nothing.
#
# Usage: open-sesame.sh <branch>
set -euo pipefail

branch="${1:?usage: open-sesame.sh <branch>}"

repo_root="$(git rev-parse --show-toplevel)"
repo_name="$(basename "$repo_root")"
wt_parent="$(dirname "$repo_root")/${repo_name}-worktrees"

folder="${branch##*/}"
wt_path="$wt_parent/$folder"

if [[ ! -d "$wt_path" ]]; then
  echo "No worktree at $wt_path — start a worktree first, then 'open sesame'." >&2
  echo "Existing worktrees:" >&2
  git worktree list >&2
  exit 1
fi

code "$wt_path"
echo "Opened VS Code on $wt_path (branch $branch)."

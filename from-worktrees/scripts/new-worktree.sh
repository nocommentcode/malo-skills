#!/usr/bin/env bash
# Create a git worktree off fresh master at the sibling location. Does NOT open VS Code.
# Progress goes to stderr; the final stdout line is the worktree path for the caller to enter.
#
# Usage: new-worktree.sh <branch> [base]
#   <branch>  branch name to create (used verbatim)
#   [base]    branch to fork from (default: origin/master, always fetched fresh)
set -euo pipefail

branch="${1:?usage: new-worktree.sh <branch> [base]}"
base="${2:-origin/master}"

repo_root="$(git rev-parse --show-toplevel)"
repo_name="$(basename "$repo_root")"
wt_parent="$(dirname "$repo_root")/${repo_name}-worktrees"

folder="${branch##*/}"                 # last path segment -> flat folder name
wt_path="$wt_parent/$folder"
mkdir -p "$wt_parent"

if git worktree list --porcelain | grep -qx "worktree $wt_path"; then
  echo "Worktree already exists at $wt_path (branch $branch)." >&2
elif git show-ref --verify --quiet "refs/heads/$branch"; then
  echo "Branch $branch exists — attaching a worktree at $wt_path." >&2
  git worktree add "$wt_path" "$branch" >&2
else
  echo "Forking $branch off fresh $base at $wt_path." >&2
  git fetch origin --quiet
  git worktree add -b "$branch" "$wt_path" "$base" >&2
fi

echo "$wt_path"

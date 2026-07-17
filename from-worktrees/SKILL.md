---
name: from-worktrees
description: Create isolated git worktrees off fresh master and work in them, open a worktree in VS Code, fold a worktree's branch into the main repo, or tear a worktree down. Use when the user wants to work on something in a worktree / start a branch off fresh master without disturbing the main checkout, says "open sesame" (open VS Code on a worktree), "fold-in" (bring a worktree's branch into the main repo), "teardown" (remove a worktree), or hits the "branch is already checked out in a worktree" error.
---

# Worktrees

The user runs several tasks at once, each isolated in its own sibling worktree under
`../<repo>-worktrees/<name>/`. Creating a worktree and opening VS Code on it are **separate**
actions — creation never opens a window; only `open sesame` does.

**Special keywords** — when the user says one of these phrases, run the matching section below:
- **`open sesame`** → open VS Code on a worktree
- **`fold-in`** → pull a worktree's branch into the main repo
- **`teardown`** → remove a finished worktree

(Creating a worktree has no keyword — it's triggered by natural language like "work on X in a worktree".)

Conventions:
- Worktree parent: `<parent-of-repo>/<repo>-worktrees/` (e.g. `../ElevateR-worktrees/`).
- Folder = the last segment of the branch (`feature/foo` → `foo/`).
- New branches fork from **fresh `origin/master`** unless the user names another base.

## Start a worktree — create off fresh master, then work in it

Triggers: "work on X in a worktree", "start a worktree for X", "spin up a worktree". Does NOT open VS Code.

1. Create it (final stdout line is the worktree path):
   ```bash
   bash ~/.claude/skills/worktrees/scripts/new-worktree.sh <branch> [base]
   ```
2. Switch this session into it: call **EnterWorktree** with `path` = that path. Edits, builds, and commits now happen in the worktree; the main repo checkout is untouched.
   (Fallback if EnterWorktree rejects the path: operate on files/commands under that absolute path via `git -C <path>`.)
3. Do the requested work there and commit as normal. To leave later, ExitWorktree with `action: "keep"` (never `remove` — teardown handles cleanup).

## Keyword: `open sesame [branch]` — open VS Code on a worktree

Opens a window; creates nothing. Errors (and lists existing worktrees) if it doesn't exist.

```bash
bash ~/.claude/skills/worktrees/scripts/open-sesame.sh <branch>
```

## Keyword: `fold-in [branch]` — pull a worktree's branch into the main repo

Use when the branch lives in a worktree but the user wants it in the **primary** checkout — this is what
resolves the "branch is already checked out at ..." error.

1. Find the worktree: `git worktree list`.
2. **Guard the worktree's work** — `git -C <wt-path> status --porcelain`. If dirty, STOP and offer to commit there first. Never remove a dirty worktree.
3. **Guard the main repo** — `git -C <repo-root> status --porcelain`. If dirty, offer `git stash push -u` (remind to pop) or abort.
4. Free the branch: `git worktree remove <wt-path>`.
5. Check it out: `git -C <repo-root> checkout <branch>`.
6. Report; if you stashed in step 3, remind the user to `git stash pop`.

## Keyword: `teardown [branch]` — remove a finished worktree

1. Find the worktree path via `git worktree list`.
2. Confirm it's clean: `git -C <wt-path> status --porcelain`. If dirty, warn and require explicit confirmation.
3. Note merge status: is `[branch]` in `git branch --merged origin/master`?
4. Remove: `git worktree remove <wt-path>` then `git worktree prune`.
5. Offer to delete the branch: `git branch -d <branch>` if merged; `git branch -D` only after the user confirms for an unmerged branch.

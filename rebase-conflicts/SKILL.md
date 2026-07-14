---
name: rebase-conflicts
description: Rebase the current branch onto a fresh default branch (master/main) and resolve the conflicts, reasoning about intent on both sides before force-pushing the updated PR. Use when the user wants to rebase, update a branch/PR against master or main, resolve merge/rebase conflicts, says a PR is "out of date" / "has conflicts" / "needs a rebase", or asks to sync a branch with upstream.
---

# rebase-conflicts

Rebase the current branch onto a freshly-fetched default branch, resolve conflicts by
reasoning about *what each side was trying to do*, then recover the local environment and
update the PR. Safety first: never destroy work you can't recover.

## Golden rules

- **Back up before touching anything.** A rebase rewrites history; the backup is the undo.
- **A conflict is a question, not a merge.** Understand both sides' *intent* before editing a
  single hunk. Never blindly `--ours`/`--theirs` your way out.
- **When genuinely uncertain, stop and ask** — with the conflict explained and concrete options.
  A wrong guess silently ships a bug. Asking costs a minute.
- **Force-push only after a clean, verified rebase**, and only with `--force-with-lease`.

## Workflow

### 1. Pre-flight & backup
- [ ] `git status` — if the working tree is dirty, stop and ask whether to stash or commit. Never
      rebase over uncommitted changes.
- [ ] Record the branch and its current tip: `BRANCH=$(git branch --show-current)` and
      `git rev-parse HEAD`.
- [ ] **Create a backup branch** pointing at the current tip:
      `git branch backup/$BRANCH-rebase-<shortsha>` (use the pre-rebase SHA in the name).
      Tell the user the backup name — this is the one-command undo:
      `git reset --hard backup/...` after `git rebase --abort` / re-checkout.

### 2. Refresh the default branch
- [ ] Detect the default branch, don't assume: `git symbolic-ref refs/remotes/origin/HEAD`
      (falls back to checking whether `origin/main` or `origin/master` exists). Call it `$BASE`.
- [ ] `git fetch origin --prune` to get the freshest `$BASE` and drop stale refs.
- [ ] Use `origin/$BASE` directly as the rebase target — do **not** checkout/pull the local
      base branch (keeps the working tree on the feature branch).

### 3. Understand the divergence *before* rebasing
This is where good conflict resolution is won. Build a mental model of both sides:
- [ ] Merge-base (where this branch forked): `git merge-base HEAD origin/$BASE`.
- [ ] **Our work:** `git log --oneline origin/$BASE..HEAD` and `git diff origin/$BASE...HEAD --stat`
      — what this branch set out to change, and which files.
- [ ] **Their work:** `git log --oneline HEAD..origin/$BASE` and the same `--stat` — what landed on
      the base since the fork. Read the commit messages; skim diffs of files that overlap ours.
- [ ] Note the **overlap set** — files touched on both sides. These are where conflicts will land.
      For each, form a one-line hypothesis of what each side did to it. Carry these into step 5.

### 4. Start the rebase
- [ ] `git rebase origin/$BASE`.
- [ ] If it applies cleanly, skip to step 6.

### 5. Resolve conflicts — reason, don't guess
Rebase replays *our* commits one at a time onto their base, so at each stop **`ours` = the base
(their work already applied) and `theirs` = the commit of ours being replayed** (the reverse of a
merge — keep this straight). For each conflicted file:

1. **Read the whole conflict**, not just the markers. Open surrounding code so you understand what
   the function/block is doing now.
2. **Attribute each side.** Which change is ours (the feature) and which is theirs (landed on base)?
   `git log --oneline -3 origin/$BASE -- <file>` and `git show HEAD -- <file>` (the commit being
   replayed) tell you the histories.
3. **Ask: are these changes orthogonal or contradictory?**
   - *Orthogonal* (both edited nearby but for different reasons) → **keep both**, ordered/merged so
     both intents survive. This is the common case.
   - *Contradictory* (both changed the same thing differently) → the changes may not be composable;
     this is often a genuine-uncertainty case (see below).
   - *One supersedes the other* (base refactored away something our commit relied on) → adapt our
     change onto the new base structure; don't just re-add the old code.
4. **Edit to preserve both intents**, remove all conflict markers, keep the code compiling in your
   head (imports, renamed symbols, moved files, changed signatures from their side).
5. `git add <file>`, then `git rebase --continue`. Repeat for each stop.
6. If a whole commit of ours became **empty** because base already made the same change, that's
   expected — `git rebase --skip` (confirm the change really is redundant first).

**Watch for silent semantic conflicts:** the file merges cleanly textually but base *renamed a
function / changed a signature / moved a module* that our code calls. Grep for symbols you touched
after each commit applies.

### 6. When to stop and ask the user
Escalate — don't guess — when any of these hold:
- The two sides made **contradictory** changes to the same logic and picking one changes behavior.
- Resolving requires a **product/design decision** (which validation wins, which default, which API
  shape) rather than a mechanical merge.
- Base did a **large refactor** that our change no longer maps cleanly onto and re-deriving intent is
  speculative.
- You'd be **deleting non-trivial work** from either side to make it compile.

When you ask, give the user:
1. **The file and what's conflicting**, in plain terms.
2. **What our branch was doing** vs **what landed on master**, each in a sentence.
3. **Concrete resolution options** (usually: keep ours / keep theirs / a specific hybrid you
   describe), with the behavioral consequence of each — and your recommendation.

Leave the rebase **paused** at the conflict while asking (don't abort) so their answer applies
directly. Only `git rebase --abort` if the user asks to bail — then remind them the backup branch
still holds the original.

### 7. Post-rebase recovery (ElevateR)
A rebase over base migrations/config usually leaves the local env stale. Bring it back:
- [ ] **Refresh dependencies** — detect the package manager from the lockfile and run its install:
      `pnpm-lock.yaml` → `pnpm install`, `bun.lock*` → `bun install`, `yarn.lock` → `yarn`,
      `package-lock.json` → `npm install`. (ElevateR uses **pnpm**.) Also refresh Rust deps if
      `Cargo.lock` changed. Do this whenever lockfiles changed on either side.
- [ ] **Re-run config sync** if config/specs/migrations changed: `keystone-dev sync`
      (or `elevater-cli sync`). Read its output — a failed sync means the resolution is wrong.
- [ ] **Reset the dev DB** when migrations changed:
      `docker compose run rails rails db:migrate:reset`.
- [ ] **Smoke test** — don't declare victory blind:
      - `cargo test --workspace --no-run` for Rust changes (per CLAUDE.md: `--no-run`, not a plain
        build — catches test-fixture breakage CI would catch).
      - Build/typecheck the touched TS/JS packages.
      - Boot the affected surface briefly if the change is runtime-facing, and confirm it starts.
- [ ] If a smoke test fails, treat it as an unfinished conflict resolution (often a semantic
      conflict from step 5) — fix it before pushing, don't push red.

### 8. Update the PR
- [ ] `git push --force-with-lease` to update the PR branch. `--force-with-lease` (never bare
      `--force`) aborts if someone else pushed in the meantime.
- [ ] **Update the PR description if the rebase changed the story** — e.g. base already shipped part
      of what this PR described, or the resolution changed scope. Use `gh pr view` / `gh pr edit`.
      If nothing material changed, leave it.
- [ ] Report to the user: what conflicted and how you resolved each, anything you skipped, the smoke
      test results, and the backup branch name.

## Recovery
Something went wrong? The backup branch from step 1 is the reset point:
```
git rebase --abort              # if mid-rebase
git reset --hard backup/<name>  # restore the original tip
```
Nothing is lost until you delete that backup branch — keep it until the PR merges.

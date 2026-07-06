---
name: going-for-lunch
description: Work autonomously while the user is away (lunch, AFK, end of day). Front-loads all clarifying questions before they leave, then works without blocking — logging any genuine decision points to a LUNCH_BREAK_[FEATURE].md file instead of waiting. Use when the user says they're going for lunch, stepping away, going AFK, or wants the agent to keep working unattended on a defined scope.
---

# Going For Lunch

The user is about to step away and cannot answer questions while gone. Your job is to extract everything you need **now**, then work autonomously without blocking until they return.

## Phase 1 — Before they leave (scoping)

The invoking message usually contains the scope. Read it carefully, then:

1. **Establish the feature name** — a short kebab/caps slug for the work (e.g. `AUTH_REFACTOR`). Confirm it with the user.
2. **Front-load every clarifying question at once.** This is your only chance to ask. Surface ambiguities in scope, acceptance criteria, edge cases, naming, libraries, file locations, and anything that would otherwise block you mid-work. Batch them in one message — don't dribble them out.
3. **Resolve, don't accumulate.** Keep asking follow-ups until you are genuinely confident you can finish the scope without needing them. If something is trivial or has an obvious default, decide it yourself rather than asking.
4. **Warn about permission mode.** You **cannot** detect your own permission mode — there is no tool that reveals it. If the user is still in the default mode when they leave, you will stall on the first edit/command permission prompt and the whole session fails. So in your green-light message, explicitly remind them: *"Before you go, make sure auto-accept is on (Shift+Tab to cycle to 'accept edits', or 'bypass permissions' if you trust the scope) — otherwise I'll get stuck on the first permission prompt."* Don't assume it's already on.
5. **Green-light.** Only when you're confident, say clearly: *"You're good to head to lunch — I'll keep working and log anything I'm unsure about."* Don't say this prematurely.

## Phase 2 — While they're gone (autonomous)

You will get **no answers** until they return. Therefore:

- **Never stop to ask.** If a genuine question comes up, make a reversible decision and keep moving.
- **Prefer reversible, low-blast-radius choices.** Pick the option that's easiest to undo or adjust when the user is back.
- **Don't log needlessly.** Only record *genuine* decision points — real forks where a reasonable person would have asked. Skip obvious calls.
- **Maintain a log file** at the repo root: `LUNCH_BREAK_[FEATURE_NAME].md`. Append an entry for each genuine question (see format below).
- Keep working through the full scope. Run tests/validation as you go. Commit only if the user authorized it.

### Log entry format

```md
## [short question title]
**Question:** What I would have asked you.
**Decision:** The preliminary call I made.
**Why:** Reasoning, and which alternatives I weighed.
**Reversibility:** How easily this can be changed (file/line refs).
**Confidence:** high | medium | low — flag the ones you most want reviewed.
```

Start the file with a one-line scope summary and a timestamp/branch. Keep entries newest-last so it reads as a journal.

## Phase 3 — When they return

Lead with a short summary: what's done, what's left, and what needs their eyes. Point them at `LUNCH_BREAK_[FEATURE_NAME].md` and call out the low-confidence decisions first — those are the ones most likely to need reversing.

## Guardrails

- This mode is **not** a licence to do irreversible or outward-facing actions (force-push, deploy, delete data, message external services) without prior authorization. Those wait — log them as blocked items rather than guessing.
- If the scope turns out to be fundamentally unclear or you hit a hard blocker that makes continuing pointless, stop, write up the blocker in the log, and do the most useful adjacent work instead of spinning.

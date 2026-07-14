---
name: lets-go
description: Bridge from a grilling/design session into implementation. Writes a comprehensive, compaction-proof plan document with phased checkboxes, then executes it phase by phase, reporting and checking in at each phase boundary. Use when grilling/design discussion wraps up and the user says "lets go", "let's build it", "write up the plan", or invokes /lets-go at any point to resume execution from an existing plan.
---

# Lets Go

One skill, two modes. Detect which one applies:

- No plan doc in `docs/plans/` for the current work → **Planning mode**: write the plan from the grilling conversation.
- A plan doc exists with unchecked phases → **Execution mode**: pick up from the first unchecked phase.

The conversation context will be compacted repeatedly during execution. **The plan doc is the only durable memory.** Everything a fresh agent would need must be in the doc, not in your head.

## Planning mode

Write the plan immediately after grilling ends, while the context is still hot. Save to `docs/plans/<slug>.md`.

**The doc is never checked in.** Keep it untracked: never `git add` it, and beware `git add -A` / `git add .` sweeping it up. It gets deleted in the final phase.

Write for a reader with zero conversation context:

- **Capture the why, not just the what.** Every decision resolved during grilling goes in with its rationale — the alternatives rejected and why. A post-compaction agent must not re-litigate settled decisions.
- **Be very detailed.** Name files, functions, types, and commands concretely. "Update the validator" is useless after compaction; `keystone-validation/src/registry.rs: add field X to RegistryBuilder` survives.
- **Single PR, no interim compat.** The whole plan lands as one PR — never add temporary shims, legacy fallbacks, or migration scaffolding to keep things working between phases. Intermediate phases may break things later phases fix, but each phase should end compiling and testable where possible.
- **Phase sizing:** each phase is one compaction-survivable chunk of work with a coherent outcome.

### Doc structure

```markdown
# <Title>

**Status:** phase N of M · <one-line where-we're-at>

## Goal
<what and why, 2–5 sentences>

## Decisions (from grilling)
- <decision> — <rationale, alternatives rejected>

## Phases

### Phase 1 — <name>
Why: <what this phase achieves and why it comes now>
- [ ] <concrete step, with file/type/command names>
- [ ] <step>

Notes:
<!-- filled during execution: deviations, mid-flight decisions, gotchas -->

### Phase N (final) — Wrap up
- [ ] Full test suite green, final smoke test
- [ ] Delete this plan doc
```

After writing it, present the plan to the user for a once-over, then start Phase 1 on their go-ahead.

## Execution mode

1. **Read the entire plan doc first** — goal, decisions, and all phase notes, not just the current phase. Then execute the first unchecked phase.
2. **TDD as you go.** Write tests with/before the code; run them and smoke-test continuously. Verify everything you can yourself — do not defer verification to the user or pester them with test requests. Only flag manual testing when something is genuinely not agent-verifiable (e.g. visual/UX feel).
3. **Update the doc as you work**, not at the end: tick checkboxes when steps complete, and record deviations from the plan, decisions made mid-flight, and gotchas in the phase's Notes — the next post-compaction agent inherits only what's written down. Keep the Status line current.
4. **At the phase boundary: report and stop.** Give a short report — what was done, what was verified and how, where we are (phase N of M), anything the user might want to eyeball — then ask before starting the next phase. Never roll into the next phase unprompted.

## Finishing

The final phase always ends with deleting the plan doc, then confirming the working tree contains only the intended changes before the PR goes up.

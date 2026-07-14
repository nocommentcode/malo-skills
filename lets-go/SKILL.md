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
- **Config work goes to Maestro, not the agent.** See "Maestro phases" below — split config-touching work into dedicated Maestro phases and never plan to edit those files yourself.

### Maestro phases (ElevateR/Keystone projects)

ElevateR projects have a dedicated studio AI, **Maestro**, that is the expert at config-level changes. **Any change to ElevateR config YAML is done via Maestro, prompted manually by the user — the agent never edits these files directly.** Config means: model specs (`backend/config/elevater_api/*.yaml`), itemsets, form fragments, modals, pages, workflows, roles, external APIs / system credentials, validation overrides — in general anything under `config/` or `backend/config/` that the framework consumes as YAML. (Code is still the agent's job: frontend TS/React, plugins, Rails/Ruby, ai-server Python, docker-compose, scripts, seeds.)

In the plan doc, config work becomes **Maestro phases**, distinct from normal (agent-executed) phases:

- Title them `### Phase N — [MAESTRO] <name>` so both humans and post-compaction agents instantly see the mode.
- The phase body is a numbered list of **ready-to-paste prompts**, each in its own fenced block. The user runs them in Maestro one at a time, in order.
- **Chunking:** one prompt = one logical cluster of related changes (e.g. "new spec + its itemsets + its role bindings" is one prompt; so is "all changes to one existing spec + its form fragment"). Maestro handles several *related* things at once well, but not ~15 unrelated changes — decompose by cohesion, not by file count.
- **Prompt quality:** each prompt must be comprehensive and self-contained — exact spec/file names, every field with its type/required-ness/enum values/FK targets, statuses and transition policies spelled out, indexes, and the *intent* in a sentence so Maestro can fill framework-idiomatic gaps. Write them like a spec, not a hint; the user should never have to improvise details mid-prompt.
- Each Maestro phase ends with a **verification checklist for the agent**: after the user reports Maestro is done, the agent reads the resulting YAML, diffs it against the intent, runs config validation, and only then ticks the phase's boxes. Discrepancies get fixed by a follow-up Maestro prompt (written by the agent), not by hand-editing.

### Doc structure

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

### Phase 2 — [MAESTRO] <name>
Why: <what this phase achieves>

**Prompt 1 — <cluster name>:**
```text
<comprehensive, self-contained Maestro prompt>
```

**Prompt 2 — <cluster name>:**
```text
<prompt>
```

Agent verification (after the user runs the prompts):
- [ ] Read the resulting YAML, confirm every field/status/policy matches the intent above
- [ ] Config validation passes
- [ ] <any behavioural check>

Notes:
<!-- -->

### Phase N (final) — Wrap up
- [ ] Full test suite green, final smoke test
- [ ] Delete this plan doc
```

After writing it, present the plan to the user for a once-over, then start Phase 1 on their go-ahead.

## Execution mode

1. **Read the entire plan doc first** — goal, decisions, and all phase notes, not just the current phase. Then execute the first unchecked phase.
1b. **If the current phase is a [MAESTRO] phase:** do not edit config files. Present the phase's prompts to the user (they run them in Maestro manually, in order), wait, then run the phase's agent-verification checklist — read the produced YAML against the stated intent, run config validation, and tick boxes only on confirmed matches. If Maestro's output deviates, write a corrective Maestro prompt for the user rather than hand-editing.
2. **TDD as you go.** Write tests with/before the code; run them and smoke-test continuously. Verify everything you can yourself — do not defer verification to the user or pester them with test requests. Only flag manual testing when something is genuinely not agent-verifiable (e.g. visual/UX feel).
3. **Update the doc as you work**, not at the end: tick checkboxes when steps complete, and record deviations from the plan, decisions made mid-flight, and gotchas in the phase's Notes — the next post-compaction agent inherits only what's written down. Keep the Status line current.
4. **At the phase boundary: report and stop.** Give a short report — what was done, what was verified and how, where we are (phase N of M), anything the user might want to eyeball — then ask before starting the next phase. Never roll into the next phase unprompted.

## Finishing

The final phase always ends with deleting the plan doc, then confirming the working tree contains only the intended changes before the PR goes up.

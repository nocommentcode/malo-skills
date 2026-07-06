---
name: prompt-iteration
description: Run an interactive session to diagnose and improve an agent's system prompt holistically. Use when the user describes an agent behaving wrong and wants to fix its prompt, says "iterate on this prompt", "the agent keeps doing X", "let's fix the prompt", or wants a prompt-iteration session. Replaces ad-hoc line-tagging with root-cause reasoning and lean-prompt discipline.
---

# Prompt Iteration

Diagnose *why* a prompt fails and fix the underlying cause — never bolt on a band-aid line per symptom. Ad-hoc tagging bloats prompts with contradictory, over-specific rules and pushes the model into the **dumb zone**: it burns capacity parsing instructions instead of reasoning. Lean prompts keep the model sharp.

## The session loop

This is an interactive loop. Each round:

1. User describes an issue (a verbal description is enough — don't demand a transcript).
2. You **diagnose root cause** (below), asking only the targeted questions you need to reason confidently.
3. You **choose the lightest intervention** and act:
   - Small, high-confidence rewording → edit directly, then explain the reasoning.
   - Large restructure, risky change, or a real trade-off → propose it and discuss before editing.
4. State *why the change is general* (what class of failure it addresses), then hand back so the user can re-test.

Stay in the loop until the user is done. Don't wrap up after one fix.

## Diagnose root cause (do this every time)

Before touching the prompt, answer: **why did this prompt produce that behavior?** Find the category:

- **Ambiguity** — the instruction can be read more than one way.
- **Missing data** — the model literally can't see what it needs → the fix is a *prompt variable*, not prose (see REFERENCE.md).
- **Conflict** — two instructions collide; the model guesses or freezes.
- **Buried** — an important rule is lost in a wall of text or sits in the wrong position.
- **Wrong altitude** — too specific (brittle, enumerates cases the model should generalize) or too vague (under-constrains).
- **Capability mismatch** — you're asking for something structurally impossible here (no tool, no data). Fix the architecture, not the wording.

Then ask: **is this one instance of a class?** Fix the class, not the single case.

## Choose the lightest intervention

Prefer, in order:

1. **Reword** an existing instruction to remove the ambiguity/conflict.
2. **Restructure / merge** — move it earlier, group related rules, delete a duplicate.
3. **Inject a variable** — when the cause is missing data.
4. **Add a new instruction** — last resort, and only at the right altitude.

Adding a line is the *least* preferred fix, not the default.

## Defend leanness (every round)

- Every token must earn its place. When you add, look for something to **cut or merge** — aim for net-neutral or net-shorter.
- One concern per instruction; collapse overlapping rules.
- High-altitude directives over enumerated edge cases — generalization beats a growing list.
- No contradictions. Two rules that can conflict will eventually conflict.
- Cut instructions the model already follows by default.
- Most important constraints go early; the model weights position.
- Prefer "do X" over long "don't" lists.

If the prompt is already bloated, treat trimming it as fair game — propose a leaner rewrite.

## Keystone v2

When the prompt belongs to a Keystone v2 agent, read [REFERENCE.md](REFERENCE.md) for how `.prompt()`, prompt variables, and auto-appended sections (skills, structured output) work — the visible template is not always the whole prompt, and "missing data" fixes are usually a `lambda state` variable.

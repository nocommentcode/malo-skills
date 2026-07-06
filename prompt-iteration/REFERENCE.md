# Reference: Keystone v2 prompt mechanics

How prompts physically work in the v2 framework (`src/keystone_ai/agents/v2/`). Use this when diagnosing a v2 agent so your fix targets the real mechanism, not just the prose.

## The `.prompt()` API

`LlmNodeBuilder.prompt(template: str, template_vars: dict | None)`

- `template` — a plain Python string with `{name}` placeholders.
- `template_vars` — maps each `{name}` to either a **static string** or a **`lambda state: str` callable**.

```python
.prompt(BRAIN_CHAT_PROMPT, {
    "current_time": lambda _: datetime.now(tz).strftime("%H:%M"),  # dynamic, from a callable
    "user_name":    lambda state: state.get("user_name", ""),     # dynamic, from State
    "data_model":   data_model_explanation,                       # static string
})
```

Prompts are stored as **Python string constants**, conventionally in a per-agent `prompt.py` (e.g. `brain_chat/v2/brain_chat_prompt.py`, `brain_chat/v3/prompt.py`). There are **no `.md`/`.jinja` prompt files** and no Jinja — it's `{name}` formatting via LangChain's `ChatPromptTemplate`.

## How variables resolve

Variables are resolved **lazily, just before each LLM call** — a `RunnablePassthrough.assign()` stage runs each callable against the current `state`, then `ChatPromptTemplate` substitutes the result. Implications:

- A callable always sees fresh state — good for time, counts, per-turn data.
- "The agent can't see X" is almost always fixed by **adding a variable**, not by describing X in prose. If the data lives in State or Context, inject it: `{"x": lambda s: s.get("x", "")}`.
- A `{name}` in the template with no matching entry in `template_vars` will error at invocation — keep them in sync.

## The visible template is not the whole prompt

Two sections get **auto-appended** at runtime, so what you read in the constant isn't everything the model sees:

- **Skills** — when the node uses `.skills(...)`, an "Available Skills" section (and any pre-loaded skills) is appended. Customize via the skills builder's `.system_prompt(...)` / `.serialiser(...)` / `.pre_load_skills(...)`. If the agent is mishandling skills, the fix may be in the skills builder, not the main template.
- **Structured output** — `.structured_output(mode="json")` appends `{format_instructions}`. Don't hand-write JSON-format rules that duplicate this.

When diagnosing, account for these — a "conflict" or "buried instruction" can come from an appended section colliding with the template.

## Inspecting the real prompt

Use debug mode to see the **final, fully-resolved** prompt (variables substituted, sections appended): `agent.debuggable()` emits `LlmNodeDebugEvent.prompt_messages`. Diagnose against what the model actually receives, not the template alone.

## Lean-prompt fixes specific to v2

- Repetitive per-turn context (IDs, names, time, current selection) → a variable, never restated prose.
- Conditional guidance ("if the user is admin…") → resolve the branch in the lambda and inject only the relevant string, rather than making the model evaluate the condition.
- Tool/skill usage rules that restate what the tool description already says → cut; let the tool/skill carry its own instructions.

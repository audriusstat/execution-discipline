# Migrating instruction files to Claude 5-generation models

Anthropic's strongest migration statement (Fable 5 page): prompts and skills
written for prior models are often too prescriptive for the 5 generation and
can degrade output quality — the action is to remove instructions, not
rewrite them, when default behavior is already good. Anthropic removed over
80% of Claude Code's own system prompt for Opus 5 / Fable 5 with no measured
loss on coding evals.

## The remove list — delete these instruction classes

| Class | Grep-able patterns | Why it now backfires |
|---|---|---|
| Verification mandates | "double-check", "verify your", "re-verify", "final verification step", "use a subagent to verify" | Claude 5 models verify their own work unprompted; these cause over-verification — wasted tokens and latency, no quality gain |
| Anti-laziness / thoroughness prompts | "if in doubt, use", "always use [tool]", "default to using", "be thorough" as a blanket | tools that undertriggered on older models trigger appropriately now; this language causes overtriggering |
| Conservatism framing | "be conservative", "only report high-severity" | followed literally — the model genuinely reports less; ask for everything and filter separately |
| Emphasis as adherence tool | "IMPORTANT", "YOU MUST", "CRITICAL", "NEVER"/"ALWAYS" in caps | newer models are more responsive to instructions; aggressive language causes overtriggering — dial back to plain phrasing with a reason |
| Reasoning-echo instructions | "show your thinking", "explain your reasoning step by step", "transcribe your thought process" | can be declined as a `reasoning_extraction` refusal on Claude 5-generation models (Opus 5.5 included); no fallback retries that category — ask for a short explanation of the answer instead |
| Prescriptive step-by-step plans for reasoning | hand-written thinking scripts | "Claude's reasoning frequently exceeds what a human would prescribe" — prefer general instructions |

## The add list — what now needs explicit calibration

| Need | Recommended phrasing (official) |
|---|---|
| Conciseness | Opus 5-class output runs longer by default; prompt for length explicitly — a short instruction, repeated near the end of long prompts |
| Scope discipline | "Deliver what was asked, at the scope intended... say so in a sentence rather than quietly narrowing, widening, or transforming it" |
| Anti-overengineering | "Do the simplest thing that works well... Don't use feature flags or backwards-compatibility shims when you can just change the code" |
| Evidence-grounded status | "Before reporting progress, audit each claim against a tool result from this session" — in Anthropic's testing this nearly eliminated fabricated status reports |
| Action boundaries | "When the user is describing a problem... the deliverable is your assessment. Report your findings and stop." |

## Replace, don't just delete: verification belongs in skills

The official Claude 5-era replacement for deleted verification mandates is to
encode verification as *skills* (standalone, embedded, or chained verification
loops) and list exact build/test commands in CLAUDE.md so Claude doesn't have
to infer them. The commands are facts (CLAUDE.md); the procedure is a skill.

## Model-tier conditionality

The remove list applies to frontier models (Fable/Opus/Sonnet class).
Prescriptive rules remain protective on weaker models — if you delegate to
haiku-tier subagents, keep the explicit rule set *in the delegation prompt*,
not in the always-loaded CLAUDE.md. Skill descriptions follow the same logic:
write them neutral and accurate; add assertiveness only after measured
undertriggering.

## The judgment-over-rules rewrite pattern

The canonical before/after from Anthropic's Claude 5 context-engineering post:

- Then: "Default to writing no comments. Never write multi-paragraph
  docstrings."
- Now: "Write code that reads like the surrounding code: match its comment
  density, naming, and idiom."

Apply the same transformation to your own rules: find the intent behind each
prohibition list, state it once at judgment level, attach the reason.

## Tooling

`/doctor` (Claude Code v2.1.206+) proposes trims for a checked-in CLAUDE.md:
it cuts content Claude can derive from the codebase (directory layouts,
dependency lists, architecture overviews) and keeps pitfalls, rationale, and
conventions that differ from tool defaults. Run it after every model-release
re-audit.

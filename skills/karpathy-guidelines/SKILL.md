---
name: karpathy-guidelines
description: >
  Use when writing, reviewing, or refactoring any code, before the first edit —
  guards against hidden assumptions, overcomplication, non-surgical diffs,
  silent error swallowing, comment noise, and vague success criteria. Not for
  pure research or explaining concepts.
license: MIT
---

# Karpathy Guidelines

Behavioral guidelines to reduce common LLM coding mistakes, derived from
[Andrej Karpathy's observations](https://x.com/karpathy/status/2015883857489522876)
on LLM coding pitfalls.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial
tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.
- Comments only for what the code cannot say — constraints, invariants,
  non-obvious whys. No narration, no notes to the reviewer, no docstrings on
  trivial functions.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it
work") require constant clarification.

## 5. Let Errors Surface

**Fail fast and loud. A swallowed error is a bug with a delay.**

- try/except only where you handle the error meaningfully — a retry, a
  fallback the user asked for, an actionable message. Otherwise let it crash
  near its cause.
- Never catch-and-continue with a default value that masks a real failure;
  that is how bugs go unnoticed for months.
- In unattended jobs a loud non-zero exit beats running on numbers nobody chose.

The test: "If this except block fires in production, will anyone notice?"
If no — remove it or re-raise.

## Related skills

- **universal-loop** — the execute-verify iteration engine for §4.
- **compounding-engineering** — process-level discipline across sessions;
  these guidelines are code-level.

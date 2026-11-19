---
name: adversarial-verify
description: >
  Use when findings, claims, or conclusions must be trusted before being
  reported or acted on — after an audit, code review, research sweep, or
  any agent-produced list of issues. Triggers: "verify these findings",
  "are these real", "kurie tikri", "patikrink radinius", "ar tikrai taip".
  Invoke proactively before presenting audit or review results to the user.
  Not for: raw discovery (agent-fanout), or verifying your own single
  change (universal-loop covers that).
---

# Adversarial Verify

*Triggers automatically when relevant; invoke directly with `/adversarial-verify` or ask, e.g. "verify these findings — which are real?".*

Plausible-but-wrong findings are the main failure mode of LLM review, and
verification by confirmation cannot catch them — a confirmer shares the
finder's biases. Refutation catches them. Silence is a feature: a short
list of survivors beats a long list of maybes.

## Core move — the skeptic panel

Spawn independent skeptics whose task is to REFUTE each finding — one agent
per lens, each taking the whole list:

> "Try to refute this claim: <finding>. Look for reasons it is wrong,
> unreproducible, or misread. If uncertain, default to refuted=true."

Majority refute → the finding dies. Report only survivors, and say how
many died — the kill count is evidence the filter actually ran.

## Lens diversity beats redundancy

If a claim can fail in several ways, N identical skeptics waste the
budget. Give each a different lens: correctness / security / performance /
does-it-actually-reproduce. Diversity catches failure modes redundancy
can't.

## Rules

- **Finder ≠ verifier.** The verifying agent must be different from the
  one that produced the finding — self-review confirms its own assumptions.
- **Default to refuted.** A skeptic who "can't rule it out" has not
  confirmed anything.
- **Scale to stakes**: quick check → one skeptic for the whole list; audit
  going to a decision-maker → 3–5 lenses, one agent each.
- **No silent caps**: sampled? truncated? Say what was dropped.

## Completeness critic — the last layer

After verification, one final agent gets a single question: "What is
missing — which angle wasn't searched, which claim wasn't verified, which
source wasn't read?" Its findings are the next work wave, not footnotes.

## Anti-patterns

- ✗ Verifying by asking "is this correct?" — confirmers agree too easily.
- ✗ The same agent finding and verifying.
- ✗ Reporting all findings with confidence labels instead of killing the
  weak ones — the reader's time is the budget you're spending.

## Relationship to other skills

- **agent-fanout** produces the findings this skill filters.
- **universal-loop** (Step 6) is the final gate for your OWN work;
  this skill is for claims produced by review at scale.

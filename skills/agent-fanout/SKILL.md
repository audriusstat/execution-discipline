---
name: agent-fanout
description: >
  Use when a task requires reading or processing more than you need to
  retain — multi-file audits, repo-wide reviews, sweeps across many modules,
  several independent investigations. Triggers: "audit", "review everything",
  "find all", "check every", "išaudituok", "peržiūrėk visus", "surask visus",
  "patikrink visus". Also invoke when your context is filling with raw file
  dumps mid-task. Not for: single-fact lookups in a known location — do
  those directly, delegation would be slower.
---

# Agent Fan-out

*Triggers automatically when relevant; invoke directly with `/agent-fanout` or ask, e.g. "audit all modules in parallel".*

Context is your scarcest resource; quality degrades as it fills with noise.
Delegation is a context firewall: the subagent burns ITS context reading
forty files and returns you a ten-line conclusion.

## Decision tree

```
Does answering require reading more than you need to retain?
├─ NO (one fact, known location) → do it yourself, directly
└─ YES
   ├─ one independent investigation → one agent
   ├─ several INDEPENDENT ones      → several agents IN PARALLEL,
   │                                  launched in one message
   └─ unknown-size discovery        → waves until 2 consecutive waves
                                      find nothing new (loop-until-dry)
```

## Delegation contract — every agent prompt contains three things

1. **TASK with boundaries** — "examine X, ignore Y". Unbounded agents wander.
2. **RETURN SHAPE** — structured data, not prose: "return JSON
   {files, risk, evidence}". The agent's final text is a return value,
   not a message to a human.
3. **DONE CRITERION** — when to stop. Without it agents stop too early
   or never.

## Flow rules

- **Scout inline first** (cheap listing), then fan out over the discovered
  work-list. You need the list's shape, not the whole task's shape.
- **Pipeline by default**: items flow through stages independently.
  Synchronize all agents only when a stage truly needs ALL prior results —
  dedup across the full set, early-exit on zero findings, cross-comparison.
- **Loop-until-dry convergence**: dedupe new findings against everything
  SEEN, not just accepted ones — otherwise rejected findings reappear every
  wave and the loop never terminates.
- **Scale to the work-list, not the verb**: one agent per genuinely
  independent, sizeable track; one agent when one can cover the list. Add an
  adversarial-verify layer when the result feeds a decision.

## Discipline after delegating

- Delegated a search → never redo it yourself. Wait.
- Relay agent conclusions to the user — reports come to you, not them.
- Keep conclusions, discard raw material; that's what the firewall is for.
- Never cap silently: if you sampled or limited coverage, say what was
  dropped.

## Relationship to other skills

- **graph-first** decides the topology; this skill executes the fan once
  the shape is fixed and the work-list is known.
- **recon-first** produces the work-list this skill fans out over.
- **adversarial-verify** filters what the fleet finds before anyone acts
  on it.

## Does this actually fire?

`FIXTURE_REPO=/path/to/repo ./eval.sh` measures it on a copy of real code:
prompts that should and should not delegate, `--repeat N` for a rate. Without
`FIXTURE_REPO` it aborts, because the generated corpus is too templated to need
delegation. The evaluated agent can only read, search, invoke skills and start
subagents.

Trigger decisions are stochastic — measured 2026-09-10, when the agent still had
Bash, at 5/5 on a corpus that does not fit, and 4/5 on an 11KB one where the
single miss was this skill's own rule applied correctly. One run is not a
measurement, and a fixture small enough to read inline cannot test delegation.

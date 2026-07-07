# fable5-discipline

Execution-discipline skill family for Claude Code, distilled from the Fable 5
orchestration playbook (`knowledge/fable5-orchestration-playbook.md`). Five
composable skills that externalize how a top-tier model plans, scouts,
delegates, verifies, and debugs — so the same discipline survives on any
model (Opus, Sonnet) and any session.

## The family

| Skill | One line |
|---|---|
| `goal-contract` | Backward planning: goal → proofs → runnable checks → steps; checks locked before the first edit. |
| `recon-first` | Ground truth before change: grep → read → write; discover invariants; look before deleting. |
| `agent-fanout` | Context firewall: delegation decision tree, three-part delegation contract, pipeline-by-default. |
| `adversarial-verify` | Refutation over confirmation: skeptic panels, lens diversity, kill count, completeness critic. |
| `two-strike-debug` | Diagnosis protocol: reproduce → read → localize → hypothesize; two failed fixes of one kind = wrong diagnosis. |

## Composition chain

```
goal-contract ──▶ recon-first ──▶ (edit loop: universal-loop)
                      │
                      ▼ work-list > context?
                 agent-fanout ──▶ adversarial-verify
                      │
                anything fails? ──▶ two-strike-debug
```

The family composes around `universal-loop` (Define Done → Execute → Verify →
Loop → Prove), which acts as the execution engine.

## Install

Personal (global for one machine): copy each skill directory into
`~/.claude/skills/` — Claude Code registers them for every project.

This repo IS `~/.claude` with an allowlist `.gitignore`: the five family skill
directories, the core skills they compose around (universal-loop,
karpathy-guidelines, compounding-engineering, deployment-check), CLAUDE.md,
the playbook, and this manifest are tracked. Everything else in `~/.claude`
(history, sessions, settings, credentials) is ignored by design — review
`.gitignore` before adding files.

Note: `skills/verification-before-completion` is a symlink into
`~/.agents/skills/` (superpowers install); only the link is versioned. Many
other skills in `~/.claude/skills/` are similar symlinks managed by that
install — they are deliberately not tracked here.

## Provenance

- Source: `knowledge/fable5-orchestration-playbook.md` (thinking path,
  heuristics H1–H10, orchestration pattern catalog §4, debug protocol §6).
- Validated 2026-07-07: trigger routing 24/24 across 2 independent judges
  vs 7 competing skills; behavioral evals 40/40 assertions (5 tasks,
  with-skill vs baseline), overhead ≈ +20% time / +5% tokens.
- Caveat: iteration-1 evals did not discriminate — the baseline also scored
  40/40, so the measured result is "no harm", not proven gain; eval-3's
  with-skill variant missed findings in orders.py. A harder iteration-2 set
  (tasks where the baseline actually fails) is still owed.

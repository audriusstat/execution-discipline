# execution-discipline

Execution-discipline skill family for Claude Code: five composable skills
that externalize how a top-tier model plans, scouts, delegates, verifies, and
debugs — so the same discipline survives on any model and any session.
Distilled from the Fable 5 orchestration playbook
(`knowledge/fable5-orchestration-playbook.md`, kept as provenance), but
model-agnostic in practice — the benchmarked boundary (see Provenance): the
skills pay off at haiku tier and below (the smallest/cheapest models, e.g.
Haiku 4.5, typically run as subagents); Sonnet-class models and up carry the
discipline from a short global CLAUDE.md alone.

Formerly `fable5-discipline`; old GitHub URLs redirect here.

## Quickstart

A [Claude Code skill](https://code.claude.com/docs/en/skills) is a folder
with a `SKILL.md` file. Claude Code reads its description at session start
and pulls the full instructions in automatically when a task matches; you can
also invoke one directly (`/writing-claude-md`) or just ask in plain words
("audit my CLAUDE.md").

Should you install? If you delegate work to haiku-tier subagents — yes, that
is where these skills measurably pay off. If you only run Sonnet-class models
and up, you likely don't need the skills themselves: copy the short global
routing from [`CLAUDE.md.example`](CLAUDE.md.example) instead.

Install everything:

```bash
git clone --depth 1 https://github.com/audriusstat/execution-discipline
cp -r execution-discipline/skills/* ~/.claude/skills/
# remove a symlink that dangles unless you use the superpowers install:
rm -f ~/.claude/skills/verification-before-completion
```

Before copying, check `ls ~/.claude/skills/` for name collisions — these
skills use generic names like `universal-loop`. Verify in a new Claude Code
session: type `/` and the skill names appear in the command list. Uninstall
by deleting a skill's directory. (The removed symlink points into a
[superpowers](https://github.com/obra/superpowers) install — keep it if you
use that.)

## The family

| Skill | One line |
|---|---|
| `goal-contract` | Backward planning: goal → proofs → runnable checks → steps; checks locked before the first edit. |
| `recon-first` | Ground truth before change: grep → read → write; discover invariants; look before deleting. |
| `agent-fanout` | Context firewall: delegation decision tree, three-part delegation contract, pipeline-by-default. |
| `adversarial-verify` | Refutation over confirmation: skeptic panels, lens diversity, kill count (findings a verifier eliminated), completeness critic. |
| `two-strike-debug` | Diagnosis protocol: reproduce → read → localize → hypothesize; two failed fixes of one kind = wrong diagnosis. |

## Core and companion skills (also tracked here)

| Skill | One line |
|---|---|
| `universal-loop` | The execution engine the family composes around: Define Done → Execute → Verify → Loop → Prove. |
| `karpathy-guidelines` | Code-level guardrails, v2: judgment-level rules with reasons attached — assumptions, simplicity, surgical diffs, verifiable goals, loud errors; v1 prescriptive form kept as an appendix for weak-model delegation. |
| `compounding-engineering` | Process-level discipline: corrections become written rules; a 3rd recurrence of a manual step becomes automation. |
| `deployment-check` | Deployment integrity checklist that plugs into universal-loop's verify step. |
| `writing-claude-md` | Audits, trims, or creates CLAUDE.md files per Anthropic's official Claude 5-era guidance: under-200-line target, per-line pruning test, content routing between CLAUDE.md / skills / path-scoped rules / hooks, and the Claude 5 remove-list for migrating older instruction files. |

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

The install-all path, registration check, collisions, and uninstall are in
Quickstart above. Variants:

Personal (global for one machine): copy each skill directory into
`~/.claude/skills/` — Claude Code registers them for every project.

Single skill without cloning everything (example: `writing-claude-md`):

```bash
git clone --depth 1 --filter=blob:none --sparse \
  https://github.com/audriusstat/execution-discipline
cd execution-discipline
git sparse-checkout set skills/writing-claude-md
cp -r skills/writing-claude-md ~/.claude/skills/
```

To wire the family into your own global routing, copy
[`CLAUDE.md.example`](CLAUDE.md.example) to `~/.claude/CLAUDE.md` (or merge
the parts you want into your existing file).

## Author's setup — do not replicate blindly

This repo happens to BE the author's `~/.claude` directory, published through
an allowlist `.gitignore`: only the skill directories listed above, the
playbook, `CLAUDE.md.example`, this manifest, and the LICENSE are tracked;
everything else (history, sessions, settings, credentials, the personal
CLAUDE.md) is ignored by design. As an outside user you should NOT clone this
repo as your own `~/.claude` — clone it anywhere and copy the `skills/`
directories you want, as shown in Quickstart.
`skills/verification-before-completion` is a symlink into `~/.agents/skills/`
(superpowers install); only the link is versioned, and other symlinked skills
in the author's setup are deliberately untracked.

## Provenance

Benchmark analyses cited below (`iteration-N/ANALYSIS.md`) live in the
author's private eval workspace and are not shipped in this repo; the numbers
are reported here as measured.

- Source: `knowledge/fable5-orchestration-playbook.md` (thinking path,
  heuristics H1–H10, orchestration pattern catalog §4, debug protocol §6).
- Validated 2026-07-07: trigger routing 24/24 across 2 independent judges
  vs 7 competing skills; behavioral evals 40/40 assertions (5 tasks,
  with-skill vs baseline), overhead ≈ +20% time / +5% tokens.
- Caveat: iteration-1 evals did not discriminate — the baseline also scored
  40/40, so the measured result is "no harm", not proven gain; eval-3's
  with-skill variant missed findings in orders.py.
- Iteration-2 (2026-07-07, hardened traps: hidden format contract, deliberate
  divergence + dynamic dispatch, misleading-symptom truncating writer,
  off-path audit findings, subtle true/false triage — each trap
  deterministically verified to fire): still 40/40 vs 40/40; skill arm cost
  +71.7s / +3903 tokens per eval. Conclusion: on Fable 5 with the global
  CLAUDE.md discipline active, "no harm, no proven gain" holds even on
  hardened evals. Confounds recorded in iteration-2/ANALYSIS.md: baseline
  inherits global CLAUDE.md (not discipline-free) and behavioral grading is
  report-based. Open questions: weaker-model transfer, clean-profile
  baseline.
- Iteration-3 (2026-07-07, same hardened evals, executor = Haiku 4.5):
  **weaker-model transfer confirmed (n=1/config)** — with_skill 95% vs
  baseline 75% (+20 pts) at +33.5s / +4580 tokens. Decisive case: baseline
  merged the validators, missed the importlib dispatch, shipped both consumer
  scripts broken (exit 1) while claiming success; recon-first found and fixed
  the dispatch. Practical routing: skills pay off on cheap-model sessions and
  subagents; on frontier models they are optional ceremony. Details:
  iteration-3/ANALYSIS.md.
- Iteration-4 (2026-07-07, eval-1 repeatability, Haiku, n=5/arm): signal
  REPLICATES — with_skill 5/5 good outcomes (3 correct merges + 2 principled
  refusals citing incident #142) vs baseline 1/5 (four runs shipped both
  consumers broken while reporting success); Fisher one-tailed p≈0.024, at
  ~zero marginal time/token cost on this eval. Clean-profile arm (global
  CLAUDE.md removed) blocked by the permission classifier — still open.
  Details: iteration-4/ANALYSIS.md.
- Iteration-5 (2026-07-08, eval-1 routing boundary, Sonnet 5, n=5/arm):
  Sonnet sits on the frontier side — 5/5 good outcomes in BOTH arms
  (every baseline found the dispatch and incident #142 unaided; Fisher
  p=1.0, cost identical). Only skill effect: refusal bias (2/5 with-skill
  runs declined the merge). Final boundary: the discipline skills pay off
  at haiku tier and below; Sonnet and up don't need them. Opus deliberately
  untested (frontier tier, expected null at the highest price). Details:
  iteration-5/ANALYSIS.md.

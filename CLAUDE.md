# Global Claude Instructions

These rules apply in every project, every session.

## Default Execution Pattern: universal-loop

For any task that involves making a change (code, config, files, commands) and
has a verifiable outcome — follow the universal-loop pattern from
`~/.claude/skills/universal-loop/SKILL.md` without waiting to be asked:

1. **Define Done** — state success criteria before touching anything
2. **Execute** — do the work
3. **Verify** — run the checks, capture actual output
4. **Loop** — if checks fail: diagnose, fix, re-run (max 5 iterations)
5. **Prove** — show evidence when done; never just say "done"

This is not optional for tasks with verifiable outcomes. It applies even when the
task seems trivial. A one-line change can break a build.

**Does not apply to:** pure research/questions, reading files, explaining concepts,
planning discussions — tasks with no runnable success check.

## Compounding Engineering (Cherny)

Process-level discipline from `~/.claude/skills/compounding-engineering/SKILL.md`:

- A user correction must become a written rule (CLAUDE.md or skill) — a lesson
  that lives only in the conversation dies at `/clear`.
- The same manual step recurring a 3rd time → propose automation
  (hook / lint / slash command / skill).
- A pattern change that leaves old and new forms coexisting → record the
  boundary durably (TODO / CLAUDE.md note), never leave it verbal-only.

## Skill Priority

When in doubt which skill to use for execution tasks, default to `universal-loop`.
Other skills (deployment-check, verification-before-completion, etc.) compose on
top of it, they don't replace it.

Layering: `universal-loop` runs the task, `karpathy-guidelines` constrains the
code, `compounding-engineering` decides what survives the task.

The fable5-discipline family composes around that core:
`goal-contract` defines DONE before the first edit → `recon-first` establishes
ground truth before touching unfamiliar code → `universal-loop` executes →
`agent-fanout` delegates when the work-list exceeds context →
`adversarial-verify` filters agent-produced findings → `two-strike-debug`
governs failure diagnosis.

Canonical over legacy: `two-strike-debug` supersedes `systematic-debugging`;
`agent-fanout` supersedes `dispatching-parallel-agents`.
`subagent-driven-development` remains only for full plan execution with
per-task subagents; delegation *decisions* belong to `agent-fanout`.

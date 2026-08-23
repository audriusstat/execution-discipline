# Model routing (benchmarked 2026-07-07 — see ~/.claude/README.md)

Frontier models (Fable/Opus/Sonnet): the rules in `~/.claude/CLAUDE.md` carry the
discipline. Skill invocation is optional — no measured outcome gain, and on Sonnet
forced skill loading added refusal bias (2/5 declined).

Haiku tier: skills are protective, not ceremonial — `recon-first` turned 1/5 good
outcomes into 5/5 (p≈0.024) at ~zero extra cost. Scope this to the projects
where you actually delegate — it is not a blanket rule.

When delegating to a haiku-tier model, paste the matching skill into the
delegation prompt ("Read and follow <path>"):

| Delegated task | Include verbatim |
|---|---|
| edits to existing code | `~/.claude/skills/recon-first/SKILL.md` |
| multi-file sweeps | `~/.claude/skills/agent-fanout/SKILL.md` |
| findings triage | `~/.claude/skills/adversarial-verify/SKILL.md` |
| failure diagnosis | `~/.claude/skills/two-strike-debug/SKILL.md` |
| execution tasks | `universal-loop`'s full procedure + the `karpathy-guidelines` appendix |

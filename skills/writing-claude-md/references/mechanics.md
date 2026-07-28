# CLAUDE.md mechanics — how the file actually behaves

Facts that explain why the length/specificity rules exist. All from the
official Claude Code docs (code.claude.com/docs).

## Delivery

CLAUDE.md content is delivered as a **user message after the system prompt**,
not as part of the system prompt. Compliance is best-effort: vague or
conflicting instructions have no guarantee of being followed. Hard
requirements belong in hooks (deterministic); true system-prompt placement
requires `--append-system-prompt` (scripting/automation).

## Load hierarchy — concatenated, never overriding

Loaded broadest to most specific, all appended together:

1. Managed policy (org): `/Library/Application Support/ClaudeCode/CLAUDE.md`
   (macOS), `/etc/claude-code/CLAUDE.md` (Linux) — cannot be excluded
2. User: `~/.claude/CLAUDE.md`
3. Project: `./CLAUDE.md` or `./.claude/CLAUDE.md` (plus every ancestor
   directory's CLAUDE.md up the tree, loaded in full at launch)
4. Local: `./CLAUDE.local.md` (gitignored; appended after CLAUDE.md)

Subdirectory CLAUDE.md files load on demand, when Claude reads files there.
Because everything concatenates, a conflict between any two files in the set
is resolved arbitrarily — the set must be reviewed as one document.

## Imports

- `@path/to/file` anywhere in the text imports that file; relative paths
  resolve against the importing file; max depth 4 hops.
- Imports load **in full at launch** — they organize content but save zero
  context. The mechanism that actually reduces load is `paths:`-scoped rules.
- Backticks around a path (`` `@src/foo.md` ``) suppress the import.
- Imports pointing outside the working directory trigger a one-time approval
  dialog when found in project files.
- AGENTS.md is not read directly — bridge with a CLAUDE.md whose first line
  is `@AGENTS.md`, or a symlink.
- CLAUDE.local.md doesn't follow you across git worktrees; import
  `@~/.claude/my-project-instructions.md` instead when you need that.

## Rules directory

`.claude/rules/*.md` (project) and `~/.claude/rules/*.md` (user; project wins
on conflict). One topic per file, descriptive filenames. Without `paths:`
frontmatter a rule loads at launch like CLAUDE.md; with `paths:` globs
(`src/api/**/*.ts`, brace expansion supported) it loads only when Claude works
with matching files — the official mechanism for cutting always-loaded
context.

## Compaction

- Project-root CLAUDE.md survives `/compact`: re-read from disk, re-injected.
- Nested CLAUDE.md files are not re-injected until that subtree is touched.
- Rules are re-injected on compaction.
- Conversation-only instructions die at compaction — promote them to
  CLAUDE.md or lose them.
- You can steer compaction from CLAUDE.md, e.g. "When compacting, always
  preserve the full list of modified files and any test commands."

## Free tokens

Block-level HTML comments (`<!-- maintainer note -->`) are stripped before
injection — notes for human maintainers cost nothing.

## Tooling

| Command | Does |
|---|---|
| `/init` | generates a starter CLAUDE.md from codebase analysis; suggests improvements if one exists; reads Cursor/Copilot rule files |
| `/doctor` (v2.1.206+) | proposes trims: cuts derivable content, keeps pitfalls and non-default conventions |
| `/context` | shows which memory files actually loaded this session |
| `/memory` | browse and edit memory files |

## Auto memory — the complementary system

Division of labor: CLAUDE.md holds instructions and rules **you** write; auto
memory holds learnings and patterns **Claude** writes (discovered build
commands, debugging insights). Auto memory lives in
`~/.claude/projects/<project>/memory/`; only the first 200 lines / 25KB of
MEMORY.md load per session, topic files load on demand. CLAUDE.md, by
contrast, loads in full regardless of length — which is why the 200-line
target is on the human. "Remember X" requests go to auto memory; say "add
this to CLAUDE.md" to target the file.

## Monorepos and large codebases

Layer per directory instead of growing one root file: root CLAUDE.md holds
repo-wide rules and a short orientation; each package gets its own CLAUDE.md
with stack-specific commands, owned by that directory's team. A single root
file either grows to cover every subsystem or stays too generic to be useful.
`claudeMdExcludes` (settings) skips other teams' files. Choose per-directory
files when directory owners maintain conventions versioned with the code;
choose path-scoped rules when conventions are managed centrally or one rule
spans scattered paths.

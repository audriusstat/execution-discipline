# Worked examples — before/after trims

## Example 1: the over-specified file (before, 41 lines shown abridged)

```markdown
# Project: Acme Dashboard

This is a React 18 + TypeScript dashboard application. The frontend lives in
src/, with components in src/components/, hooks in src/hooks/, utilities in
src/utils/, and API clients in src/api/. State management uses Zustand.        <!-- derivable: /doctor deletes this -->

IMPORTANT: You MUST ALWAYS run the linter after every change!                   <!-- emphasis + verification mandate -->
NEVER commit without double-checking your work thoroughly.                      <!-- remove list: verification + caps -->

## Code style
- Write clean, readable, maintainable code                                      <!-- self-evident: zero signal -->
- Follow React best practices                                                   <!-- generic: model knows them -->
- Use TypeScript properly with correct types                                    <!-- generic -->
- Use 2-space indentation                                                       <!-- keep: differs-from-default fact -->

## Deployment procedure
1. Run npm run build
2. Check the bundle size report
3. Upload sourcemaps to Sentry with npm run sentry:upload
4. Deploy with npm run deploy:prod
5. Verify the health endpoint returns 200
6. If it fails, roll back with npm run deploy:rollback                          <!-- procedure: belongs in a skill -->

## API documentation
The /api/users endpoint accepts GET with query params page, limit, sort...     <!-- API docs: link instead -->
```

## Example 1: after the trim (9 content lines)

```markdown
# Acme Dashboard

## Commands
- npm run lint: lint (CI blocks on warnings)
- npm test -- --watch=false: full suite; integration tests need `docker compose up db`

## Style
- 2-space indentation
- Zustand for state; avoid adding a second state library

## Gotchas
- Bundle budget is 250KB gzipped; CI fails above it
- API reference: docs/api.md
```

What moved where:
- Deployment procedure → `.claude/skills/deploying/SKILL.md` (loads on demand)
- "MUST run linter" → a PostToolUse hook if it's truly mandatory (hooks are
  deterministic; CLAUDE.md is advisory) — or just the lint command as a fact
- Codebase layout, generic style rules, API docs → deleted or linked
- Verification mandates → deleted (Claude 5 models verify unprompted)

## Example 2: judgment-level rewrite of a prohibition pile

Before:
```markdown
- Do not write comments unless absolutely necessary
- NEVER write multi-paragraph docstrings
- Do not add JSDoc to internal functions
- Avoid inline comments that explain what the code does
```

After (one line, same intent, Anthropic's canonical phrasing):
```markdown
- Write code that reads like the surrounding code: match its comment density, naming, and idiom
```

## Example 3: a path-scoped rule extracted from CLAUDE.md

`.claude/rules/api-handlers.md`:
```markdown
---
paths:
  - src/api/**/*.ts
---
- Handlers return Result<T, ApiError>; never throw across the handler boundary
- Every new endpoint needs an entry in src/api/registry.ts
```

These two lines used to sit in the root CLAUDE.md, loading for every session
including pure-frontend work. Path-scoping loads them only when API files are
touched.

## Example 4: what a good user-level (~/.claude/CLAUDE.md) file holds

Personal, cross-project preferences only — never project facts:
```markdown
# Personal preferences
- Commit messages: conventional commits (feat:/fix:/chore:)
- When a task produces a file, print its absolute path at the end
- Prefer rg over grep in suggested commands
```

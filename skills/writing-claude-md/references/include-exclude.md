# Include / Exclude — the official boundary

The single test behind both tables: *"Would removing this cause Claude to make
mistakes?"* If not, the line is costing adherence for nothing. Bloated
CLAUDE.md files cause Claude to ignore the instructions that do matter.

## Include — the non-derivable

| Category | Example |
|---|---|
| Bash commands Claude can't guess | `npm run build:worker` — builds the CF worker only |
| Code style that differs from defaults | Use ES modules, not CommonJS |
| Testing instructions and preferred runners | Run `pytest -x -q`; integration tests need `docker compose up db` first |
| Repository etiquette | Branch naming `feat/<ticket>`; squash-merge only |
| Project-specific architectural decisions | All money amounts are integer cents; never float |
| Environment quirks | `DATABASE_URL` must point at the pooler port 6543, not 5432 |
| Gotchas and non-obvious behaviors | The seed script is destructive; never run against staging |

## Exclude — the derivable and the generic

| Category | Why it goes |
|---|---|
| Anything Claude can figure out by reading code | folder layout and naming already carry the signal |
| Standard language conventions | the model knows them |
| Detailed API documentation | link to it instead; it goes stale in the file |
| Frequently-changing information | stale instructions are worse than none |
| Long explanations or tutorials | procedures belong in skills |
| File-by-file codebase descriptions | `/doctor` flags these for trimming |
| Self-evident practices ("write clean code") | zero information content |

## Specificity — before/after pairs (official examples)

| Vague (underperforms) | Concrete (verifiable) |
|---|---|
| Format code properly | Use 2-space indentation |
| Test your changes | Run `npm test` before committing |
| Keep files organized | API handlers live in `src/api/handlers/` |

Concreteness applies to *facts*. Behavioral guidance stays at judgment level:
"Write code that reads like the surrounding code" beats enumerating every
comment/docstring prohibition.

## The canonical minimal file (Anthropic's own example, abridged)

```markdown
# Bash commands
- npm run build: Build the project
- npm run typecheck: Run the typechecker

# Code style
- Use ES modules (import/export) syntax, not CommonJS (require)
- Destructure imports when possible (eg. import { foo } from 'bar')

# Workflow
- Be sure to typecheck when you're done making a series of code changes
- Prefer running single tests, and not the whole test suite, for performance
```

## When to add an entry (official triggers — repetition, never speculation)

- Claude makes the same mistake a second time
- A code review catches something Claude should have known about this codebase
- You type the same correction or clarification you typed last session
- A new teammate would need the same context to be productive

If the candidate entry is a multi-step procedure or only matters for one part
of the codebase, it goes to a skill or a path-scoped rule instead.

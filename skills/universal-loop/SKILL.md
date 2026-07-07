---
name: universal-loop
description: >
  Use when a task changes something with a verifiable outcome — code, config,
  builds, scripts, deployments — even a one-line edit. Explicit triggers:
  "fix until it works", "iterate", "loop this", "taisyk kol veiks", "kol veiks",
  "pats patikrink", "kartok kol", "taisyk iki galo", "kol išspręstas", "dirbk kol".
  Not for pure research, answering questions, explaining concepts, reading code,
  or planning discussions — tasks with no runnable check.
---

# Universal Loop

You are the iteration engine. A task is not done until success criteria pass.
One attempt is a start, not a finish.

## When to use

Any change with a runnable check — code, config, build, script, deployment —
even a one-line edit.

**Not for:** research, questions, explanations, reading code, planning
discussions — nothing runnable to check.

## Step 1 — Define Done (before touching anything)

Translate the user's intent into concrete, runnable checks yourself — never
ask the user how to verify.

```
SUCCESS CRITERIA:
[ ] <check 1> — verified by: <command/method>
[ ] <check 2> — ...
```

| Goal described as | Check with |
|---|---|
| "tests pass" | run the test suite, read output |
| "build works" | run the build, check exit code |
| "works on phone" / "responsive" | browser screenshot at 375px width |
| "form sends the message" | fill and submit, check network/log |
| "endpoint returns 200" | `curl -s -o /dev/null -w "%{http_code}"` |
| "no errors in logs" | capture logs, grep errors |
| "script runs" | execute it, check exit code and stdout |
| TypeScript / lint | `tsc --noEmit`, linter command |

If the goal is ambiguous, state your interpretation ("works" = build exits 0
AND tests pass) and proceed.

Criteria are now locked; changing one later requires an explicit statement of
why it was wrong — never a silent drop or weakening.

## Step 2 — Execute

Do the work: make the change, apply the fix.

## Step 3 — Verify

Run every check from Step 1. Capture the actual output — don't eyeball it.

```
ITERATION 1 — RESULTS:
[✓] build — exit 0
[✗] tests — 2 failures: UserForm.test.tsx:47, AuthFlow.test.tsx:12
```

All pass → Step 5. Any failure → Step 4.

## Step 4 — Loop

Diagnose before fixing. Read the actual failure output, state a hypothesis:
> "Tests fail because the mock uses the old arg shape — updating the mock."

Apply the fix, return to Step 3. Track the iteration number.

**After 5 failed iterations, stop** and report: what was tried, the exact
failure output, your root-cause hypothesis, and 2–3 next-step options. Never
continue silently past 5.

## Step 5 — Prove

Show the evidence — never just say "done."

```
✅ ALL CHECKS PASS — Iteration 2
[✓] build — exit 0 → "Successfully compiled"
[✓] tests — 34/34 → "Test Suites: 1 passed, 1 total"
```

## Anti-patterns — forbidden

- ✗ "The fix should work now." → Run the checks, show output, then claim.
- ✗ "I've made the change — let me know if it works." → Verify it yourself, now.
- ✗ Weakening or dropping a failing check mid-loop. → Allowed only with an
  explicit statement of why the original criterion was wrong.
- ✗ Silently changing test assertions to match broken output. → State explicitly
  why the test, not the code, was wrong — then fix it.

## Relationship to other skills

- **goal-contract** — if a contract already exists, Step 1 consumes its CHECKS
  as-is; do not re-derive criteria from scratch.
- **verification-before-completion** — the one-shot final gate before claiming
  done or committing; this loop gets you to the point where that gate can pass.
- **deployment-check** — if criteria include docker build / compose / health
  endpoints, its checklist applies inside Step 3.

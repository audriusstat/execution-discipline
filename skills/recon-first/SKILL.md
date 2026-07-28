---
name: recon-first
description: >
  Use before modifying, deleting, or reconfiguring anything you have not
  read in this session — bug-adjacent edits, feature changes, config
  updates, file removals. Triggers: "change", "update", "delete", "remove",
  "pakeisk", "atnaujink", "ištrink", "pašalink" aimed at existing code or
  config. Invoke especially when you feel ready to edit from memory of a
  file — that is exactly the failure this skill prevents. Not for:
  greenfield files, pure reading or explaining, or code fully read moments
  ago in this session.
---

# Recon First

*Triggers automatically when relevant; invoke directly with `/recon-first` or ask, e.g. "recon the code before changing it".*

Never trust your memory of a file over the file. Cheap reconnaissance
before expensive action — the model that scouts discovers the project's
invariants; the model that writes from memory breaks them.

## The order of operations

```
grep → read → write
codebase → user
```

- **Grep before read**: locate all occurrences before opening files — the
  work-list (how many places, which files) decides everything downstream.
- **Read before write**: open the actual target before editing it. Files
  drift; your memory doesn't get the notification.
- **Codebase before user**: facts you can check yourself (does X exist?
  what calls Y?) are never questions for the user. Ask only about
  preferences and priorities.

## What recon is looking for

1. **Ground truth** — what the code actually says now, not what it said
   when you last saw it or what its name implies.
2. **Invariants** — deliberate separations that look like duplication:
   two similar vocabularies, roles vs subscriptions, parallel category
   systems. If two things look mergeable, first find out why they are two.
3. **The work-list** — the full set of sites the change touches. This
   determines whether to do it yourself or delegate (see agent-fanout).
4. **Blast radius before deletion** — before removing anything, look at
   what it actually is and who references it. If what you find contradicts
   how it was described, surface that instead of proceeding.

## Timebox

Recon is reconnaissance, not comprehension. Stop when you have the
work-list and the invariants at risk — not when you understand everything.
For most edits this is minutes, not an afternoon.

## Anti-patterns

- ✗ Editing a file you haven't opened this session.
- ✗ "Fixing" apparent duplication without checking whether it's deliberate.
- ✗ Deleting a file based on its name or your memory of it.
- ✗ Asking the user a fact the codebase can answer in one grep.

## Relationship to other skills

- **goal-contract** defines what done is; recon establishes what exists.
  Contract first, recon second, edits last.
- **agent-fanout** takes over when the work-list is bigger than your context.

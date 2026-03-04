---
name: checkpoint
description: Mid-task progress snapshot — what's done, what's left, any blockers
user-invocable: true
---

# /checkpoint

Take a mid-task progress snapshot. Output the following sections:

## Done
List what has been completed so far:
- Files created or modified (with brief description of changes)
- Commands run and their outcomes
- Decisions made

## Remaining
List what is left to do:
- Remaining steps from the original plan (if one exists)
- Any new tasks discovered during implementation

## Blockers & Open Questions
List anything that is blocking progress or needs user input:
- Errors encountered and their status (resolved / unresolved)
- Ambiguities that need clarification
- Dependencies that are missing or unclear

## Git Status
Run `git status` and `git diff --stat` to show:
- Current branch
- Uncommitted changes
- Staged vs. unstaged files

This checkpoint is for re-orientation. After outputting it, ask: "Continue with the current plan, or adjust?"

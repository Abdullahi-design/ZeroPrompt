---
name: safe-push
description: Pre-push safety checklist — verify branch, lint, test, and confirm before pushing
user-invocable: true
---

# /safe-push

Run the pre-push safety checklist. Do NOT push until all checks pass and the user confirms.

## Step 1: Branch Check

Run `git branch --show-current`.
- If on `main` or `master`: **HARD BLOCK.** Output:
  > "You are on `main`. Pushing directly to main is blocked. Create a feature branch first."
  Stop immediately. Do not continue.

## Step 2: Uncommitted Changes

Run `git status`.
- If there are uncommitted changes: show them and warn the user.
  > "You have uncommitted changes. Commit or stash them before pushing."
- If clean: continue.

## Step 3: Lint

Detect and run the project's lint command.
- If lint fails: report errors. Do not block the push, but warn clearly.
- If no lint command: skip and note it.

## Step 4: Tests

Detect and run the project's test command.
- If tests fail: report failures. Warn the user but let them decide.
- If no test command: skip and note it.

## Step 5: Push Target

Run `git log origin/$(git branch --show-current)..HEAD --oneline 2>/dev/null || git log --oneline -5`.
Show:
- Current branch name
- Remote it will push to
- Commits that will be pushed

## Step 6: Final Confirmation

> "Ready to push branch `[branch]` to `origin/[branch]` with [N] commit(s). Confirm?"

Only push after explicit user confirmation.

---
name: ship
description: Run a full safe shipping sequence — lint, test, commit, push, and generate PR description
arguments:
  - name: feature
    description: Description of the feature or change being shipped
    required: true
user-invocable: true
---

# /ship $ARGUMENTS

Run the full safe shipping sequence. Abort and report at any step that fails.

## Step 1: Check Branch

Run `git branch --show-current`.
- If on `main` or `master`: create a feature branch with a descriptive name based on the feature description (e.g., `feat/add-user-auth`).
- If already on a feature branch: continue.

## Step 2: Lint & Test

Run the project's lint command (check `package.json` scripts, `Makefile`, or equivalent):
- If lint fails: report errors and abort. Do not proceed.
- If no lint command exists: skip and note it.

Run the project's test command:
- If tests fail: report failures and abort. Do not proceed.
- If no test command exists: skip and note it.

## Step 3: Stage & Review

Run `git add -A` then `git diff --cached --stat`.
- Show the user what files are staged and the line change counts.
- If nothing is staged, report "Nothing to ship" and stop.

## Step 4: Commit

Write a conventional commit message based on the changes:
- Format: `type(scope): description` (e.g., `feat(auth): add JWT token refresh`)
- Keep the subject line under 72 characters.
- Add a body if the change is non-trivial.

Create the commit.

## Step 5: Push

Push the current branch to origin:
```bash
git push -u origin HEAD
```
- **Never push to `main` or `master`.** If somehow on a protected branch, abort immediately.

## Step 6: PR Description

Output a pull request description template:

```markdown
## Title
[Short descriptive title]

## Summary
[What changed and why]

## Type of Change
- [ ] New feature
- [ ] Bug fix
- [ ] Refactor
- [ ] Documentation
- [ ] Other

## Testing
[How this was tested — commands run, scenarios verified]

## Notes
[Anything reviewers should know]
```

Report: "Shipped successfully. Branch pushed. Use the PR template above to open a pull request."

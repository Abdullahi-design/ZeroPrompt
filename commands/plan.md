---
name: plan
description: Create a detailed implementation plan before writing any code
arguments:
  - name: task
    description: Description of the task to plan
    required: true
user-invocable: true
---

# /plan $ARGUMENTS

You are creating an implementation plan. Do NOT write any code yet.

Follow these steps exactly:

1. **Restate the task** in your own words to confirm understanding. Be specific about what will change and what the expected outcome is.

2. **List affected files and systems.** For each file:
   - Does it exist yet? (new vs. modify)
   - What will change in it?

3. **Identify risks and irreversible actions.** Flag anything that:
   - Modifies a database schema
   - Changes shared configuration
   - Deletes or moves files
   - Affects authentication or authorization
   - Could break existing functionality

4. **Step-by-step implementation plan.** Numbered list. Each step should be:
   - Concrete (not "refactor the code" but "extract the validation logic from `handleSubmit` into a `validateForm` function in `utils/validation.ts`")
   - Small enough to be a single commit
   - Ordered by dependency (do foundational changes first)

5. **Ask for confirmation:**
   > "Confirm to proceed, or adjust the plan?"

**Do NOT write any code until the user confirms the plan.**

---
name: explain
description: Explain what code, a file, or a command does in plain language
arguments:
  - name: target
    description: The code, file path, or command to explain
    required: true
user-invocable: true
---

# /explain $ARGUMENTS

Explain the referenced code, file, or command in plain language. Structure your response as follows:

## What It Does
Describe the functionality in plain, non-technical language first, then add technical details. If it's a file, explain its role in the project. If it's a command, explain what it will do when executed.

## Why It Exists
Infer the purpose from context — the file's location, naming, imports, what calls it, what it calls. Explain the problem it solves or the role it plays in the system.

## Risks & Side Effects
List any risks of modifying or running this:
- Does it affect shared state or external systems?
- Does it have side effects (file writes, network calls, database changes)?
- Are there implicit dependencies that could break?
- Could changes here cascade to other parts of the system?

## Safe to Touch?

Give one of three verdicts with reasoning:

- **Yes** — Self-contained, well-tested, low blast radius. Changes here are unlikely to break anything.
- **With caution** — Has dependencies or side effects. Changes are fine but require testing and review.
- **No** — Critical path, widely depended on, or poorly tested. Changes here are high-risk and should be planned carefully.

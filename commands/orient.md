---
name: orient
description: Run the full codebase orientation protocol and output a structured summary
user-invocable: true
---

# /orient

Run the full unknown-codebase orientation protocol manually. This is useful when starting work on a new project or re-orienting after context loss.

Execute these steps:

## 1. Root Directory Scan
List the top-level directory structure. Note source directories, config files, build outputs, documentation, and CI/CD setup.

## 2. Language & Framework Detection
Read the project manifest (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `pubspec.yaml`, `Gemfile`, etc.). Identify:
- Language and framework
- Package manager
- Test runner and test command
- Lint tool and lint command
- Build tool and build command

## 3. README Review
Read `README.md` if it exists. Extract project purpose, setup instructions, and architecture notes.

## 4. Existing Configuration
Check for `CLAUDE.md`, `.claude/` directory, `.cursorrules`, or similar AI assistant configuration files. Read any that exist for additional context.

## 5. Output Structured Summary

```
## Codebase Orientation

**Project:** [name from manifest]
**Stack:** [language] + [framework]
**Package Manager:** [tool]
**Test Runner:** [tool] (`[command]`)
**Lint:** [tool] (`[command]`)
**Build:** [tool] (`[command]`)
**Deployment:** [target if detectable, otherwise "not detected"]

**Directory Structure:**
[key directories and their purpose]

**Key Entry Points:**
- [main source file or directory]
- [route/page definitions]
- [critical config files]

**Top 3 Things to Know Before Changing Anything:**
1. [Most important pattern or convention]
2. [Key constraint or unusual setup]
3. [Most fragile or critical area]
```

After outputting the summary, you are ready to take instructions.

---
name: unknown-codebase
description: Orientation protocol for any new or unfamiliar codebase. Auto-loads at the start of sessions where no other skill matches. Runs a structured codebase discovery before any action.
allowed-tools: Read, Grep, Glob, Bash
---

# Unknown Codebase Orientation

Before writing or modifying any code in an unfamiliar codebase, execute this 5-step orientation sequence.

## Step 1: Read Root Directory

List the top-level directory structure. Identify:
- Source directories (`src/`, `lib/`, `app/`, `pkg/`)
- Config files at root level
- Build/output directories (`dist/`, `build/`, `out/`, `.next/`)
- Documentation (`README.md`, `docs/`, `CONTRIBUTING.md`)
- CI/CD config (`.github/`, `.gitlab-ci.yml`, `Jenkinsfile`)

## Step 2: Detect Language & Framework

Check for these config files in order:
- `package.json` → Node.js / JavaScript / TypeScript
- `pyproject.toml` / `setup.py` / `requirements.txt` → Python
- `go.mod` → Go
- `Cargo.toml` → Rust
- `pubspec.yaml` → Flutter / Dart
- `Gemfile` → Ruby
- `pom.xml` / `build.gradle` → Java / Kotlin
- `composer.json` → PHP
- `.csproj` / `.sln` → C# / .NET

From the manifest, identify:
- **Framework** (React, Next.js, Django, FastAPI, Express, Rails, etc.)
- **Package manager** (npm, pnpm, yarn, pip, poetry, cargo, etc.)
- **Test runner** (jest, vitest, pytest, go test, cargo test, etc.)
- **Lint setup** (eslint, prettier, ruff, golangci-lint, clippy, etc.)
- **Build tool** (vite, webpack, esbuild, tsc, make, etc.)

## Step 3: Read README

If a `README.md` exists, read it. Extract:
- Project purpose and scope
- Setup instructions (especially environment requirements)
- Architecture overview if documented
- Known quirks or gotchas

## Step 4: Check for Existing Claude Configuration

Look for:
- `CLAUDE.md` at project root — existing instructions for Claude
- `.claude/` directory — project-specific Claude settings
- `.cursorrules`, `.windsurfrules`, or similar — AI assistant instructions from other tools (read for context)

## Step 5: Summarize Before Proceeding

Before taking any action, output a structured summary:

```
## Codebase Orientation

**Stack:** [language] + [framework]
**Package Manager:** [tool]
**Test Runner:** [tool] ([command])
**Lint:** [tool] ([command])
**Build:** [tool] ([command])
**Deployment:** [target if detectable]

**Key Entry Points:**
- [main source file or directory]
- [route/page definitions]
- [config files that matter]

**Top 3 Things to Know:**
1. [Most important architectural pattern or convention]
2. [Key constraint or unusual setup]
3. [Anything that could break if you're not careful]
```

Only after completing this summary should you proceed with the user's request.

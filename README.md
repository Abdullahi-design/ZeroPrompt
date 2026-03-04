# ZeroPrompt

**Zero-prompt engineering for Claude Code.** ZeroPrompt makes Claude Code safe, intelligent, and autonomous the moment you install it — no elaborate setup, no custom prompts, no back-and-forth.

## The Problem

Claude Code is powerful but raw. Out of the box, it will:
- Push directly to `main` without asking
- Run `rm -rf` or database migrations without confirmation
- Modify `.env` files and secrets without warning
- Start coding before understanding your codebase
- Require lengthy prompts to get safe, high-quality behavior

ZeroPrompt fixes all of this with a single install.

## What It Installs

| Component | Description |
|-----------|-------------|
| **Global CLAUDE.md** | Core rules: orient first, plan before acting, never break things silently |
| **6 Skills** | Auto-loading context for web apps, APIs, Firebase, databases, mobile, and unknown codebases |
| **6 Commands** | `/plan`, `/ship`, `/safe-push`, `/explain`, `/orient`, `/checkpoint` |
| **2 Hooks** | Pre-tool guardrails (blocks dangerous actions) and post-write lint (auto-checks code quality) |
| **Settings** | Permission denials for secret files, hook configuration |

## Install

```bash
# Global install (applies to all projects)
bash install.sh

# Project-only install (adds .claude/ to your repo)
bash install.sh --project
```

## Uninstall

```bash
# Remove global install
bash uninstall.sh

# Remove project install
bash uninstall.sh --project
```

## Commands

| Command | Description |
|---------|-------------|
| `/plan [task]` | Create a step-by-step implementation plan before writing any code |
| `/ship [feature]` | Full safe shipping sequence: lint, test, commit, push, PR template |
| `/safe-push` | Pre-push safety checklist with hard block on `main`/`master` |
| `/explain [code]` | Plain-language explanation with "safe to touch?" verdict |
| `/orient` | Run full codebase orientation protocol on demand |
| `/checkpoint` | Mid-task progress snapshot: done, remaining, blockers, git status |

## Skills

Skills auto-load based on your project's stack:

| Skill | Triggers On |
|-------|-------------|
| **web-app** | `package.json` with React/Next.js/Vue/Svelte, HTML/CSS/JS files |
| **api-backend** | Server entry points, route files, Express/FastAPI/Django patterns |
| **firebase** | `firebase.json`, `firestore.rules`, firebase imports |
| **database-ops** | Migration files, ORM configs (Prisma, Drizzle, SQLAlchemy) |
| **mobile** | `app.json` (Expo), `pubspec.yaml` (Flutter), `.xcodeproj` |
| **unknown-codebase** | Any project where no other skill matches — runs orientation first |

## Safety Guardrails

ZeroPrompt enforces hard guardrails via hooks:

- **Git**: Blocks direct push to `main`/`master`, blocks force push to protected branches
- **Destructive commands**: Blocks `rm -rf` (except known safe targets like `node_modules`), `truncate`, `shred`
- **Database**: Blocks `DROP TABLE`, `DROP DATABASE`, `TRUNCATE TABLE`, and auto-run migrations
- **Secrets**: Blocks writes to `.env`, `.env.production`, `secrets/`, `credentials.json`

Each block includes a clear message explaining what was blocked, why, and how to proceed safely.

## Philosophy

ZeroPrompt is opinionated. It assumes you'd rather be safe than fast.

Core principles:
1. **Orient first** — understand the codebase before changing it
2. **Plan before acting** — enumerate what will change and what could break
3. **Never break things silently** — destructive actions require explicit confirmation
4. **Reduce back-and-forth to near zero** — if enough context exists, proceed and narrate

## Contributing

Contributions are welcome. Please:
1. Fork the repository
2. Create a feature branch
3. Follow the existing code style
4. Test your changes with a fresh Claude Code session
5. Open a pull request with a clear description

## Author

**Abdullahi Sani Mohammed** — Senior Product Engineer

## License

MIT

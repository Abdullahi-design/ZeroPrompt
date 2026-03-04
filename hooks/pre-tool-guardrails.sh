#!/usr/bin/env bash
# ZeroPrompt Pre-Tool Guardrails
# Fires before Bash and Write tool executions to block dangerous operations.
#
# This hook receives tool input via environment variables:
#   $TOOL_NAME   — the tool being invoked (Bash, Write, etc.)
#   $TOOL_INPUT  — JSON string of the tool's parameters
#
# Exit 0 to allow, exit 2 to block with message on stderr.

set -euo pipefail

TOOL_INPUT="${TOOL_INPUT:-}"
TOOL_NAME="${TOOL_NAME:-}"

# Helper: block with message
block() {
  echo "" >&2
  echo "🚫 ZeroPrompt blocked: $1" >&2
  echo "Reason: $2" >&2
  echo "To proceed: $3" >&2
  echo "" >&2
  exit 2
}

# Extract the command from Bash tool input
if [ "$TOOL_NAME" = "Bash" ]; then
  # Extract command from JSON input
  COMMAND=$(echo "$TOOL_INPUT" | grep -o '"command"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*"command"[[:space:]]*:[[:space:]]*"//;s/"$//' || true)

  if [ -z "$COMMAND" ]; then
    exit 0
  fi

  # --- Git guardrails ---

  # Block direct push to main/master
  if echo "$COMMAND" | grep -qE 'git\s+push\s+.*\b(main|master)\b'; then
    block "git push to protected branch" \
      "Pushing directly to main/master can overwrite production code and bypass code review." \
      "Create a feature branch first: git checkout -b feat/your-feature"
  fi

  # Block force push
  if echo "$COMMAND" | grep -qE 'git\s+push\s+.*--force'; then
    # Allow force push to feature branches (not main/master)
    if echo "$COMMAND" | grep -qE 'git\s+push\s+.*--force.*\b(main|master)\b'; then
      block "git push --force to protected branch" \
        "Force pushing to main/master can permanently destroy commit history." \
        "If you must force push, do it on a feature branch only."
    fi
  fi

  # --- Destructive bash commands ---

  # Block rm -rf with broad paths
  if echo "$COMMAND" | grep -qE 'rm\s+-[a-zA-Z]*r[a-zA-Z]*f|rm\s+-[a-zA-Z]*f[a-zA-Z]*r'; then
    # Allow rm -rf for known safe directories
    if echo "$COMMAND" | grep -qE 'rm\s+-rf\s+(node_modules|dist|build|\.next|__pycache__|\.cache|tmp|\.tmp|coverage|\.turbo)'; then
      exit 0
    fi
    block "rm -rf (recursive force delete)" \
      "Recursive force delete can permanently destroy files and directories." \
      "Specify the exact path and confirm with the user first. Safe targets: node_modules, dist, build, .next, __pycache__, .cache, tmp, coverage"
  fi

  # Block truncate
  if echo "$COMMAND" | grep -qE '\btruncate\b'; then
    block "truncate command" \
      "Truncate permanently destroys file contents." \
      "Confirm the target file and intent with the user first."
  fi

  # Block shred
  if echo "$COMMAND" | grep -qE '\bshred\b'; then
    block "shred command" \
      "Shred permanently and irreversibly destroys file data." \
      "Confirm the target file and intent with the user first."
  fi

  # --- Database guardrails ---

  # Block DROP TABLE / DROP DATABASE / TRUNCATE TABLE in SQL
  if echo "$COMMAND" | grep -qiE '\b(DROP\s+TABLE|DROP\s+DATABASE|TRUNCATE\s+TABLE)\b'; then
    block "destructive SQL operation" \
      "DROP TABLE/DATABASE and TRUNCATE permanently destroy data." \
      "Show the user the exact SQL, confirm they have a backup, and get explicit confirmation."
  fi

  # Block migration run commands — require confirmation
  if echo "$COMMAND" | grep -qE 'prisma\s+migrate\s+deploy|sequelize\s+db:migrate\b|alembic\s+upgrade'; then
    block "database migration execution" \
      "Running migrations can permanently alter your database schema." \
      "First show the migration diff, confirm the target database, and get explicit user confirmation."
  fi

  # --- Secrets guardrails ---

  # Block writing to .env files via echo/cat redirection
  if echo "$COMMAND" | grep -qE '>\s*\.env|>\s*\.env\.|>\s*secrets/|>\s*credentials\.json'; then
    block "write to secrets/env file" \
      "Modifying environment or credential files can expose secrets or break deployments." \
      "Ask the user to manually edit the file, or confirm the exact change first."
  fi
fi

# Guard Write tool targeting sensitive files
if [ "$TOOL_NAME" = "Write" ]; then
  FILE_PATH=$(echo "$TOOL_INPUT" | grep -o '"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*"file_path"[[:space:]]*:[[:space:]]*"//;s/"$//' || true)

  if [ -z "$FILE_PATH" ]; then
    exit 0
  fi

  # Block writes to .env files
  if echo "$FILE_PATH" | grep -qE '\.env($|\.)'; then
    block "write to .env file" \
      "Modifying environment files can expose secrets or break deployments." \
      "Ask the user to manually edit the .env file, or confirm the exact change first."
  fi

  # Block writes to secrets directory
  if echo "$FILE_PATH" | grep -qE 'secrets/|credentials\.json'; then
    block "write to secrets/credentials file" \
      "Modifying credential files can expose secrets or break authentication." \
      "Ask the user to manually edit the file, or confirm the exact change first."
  fi
fi

# If no guardrail triggered, allow the action
exit 0

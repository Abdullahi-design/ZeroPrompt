#!/usr/bin/env bash
# ZeroPrompt Post-Write Lint Hook
# Fires after file write operations. Detects the project's linter and runs it
# on the modified file. Reports errors inline without blocking.
#
# This hook receives tool output via environment variables:
#   $TOOL_NAME   — the tool that was invoked
#   $TOOL_INPUT  — JSON string of the tool's parameters

set -uo pipefail

TOOL_INPUT="${TOOL_INPUT:-}"

# Extract the file path from the Write tool input
FILE_PATH=$(echo "$TOOL_INPUT" | grep -o '"file_path"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*"file_path"[[:space:]]*:[[:space:]]*"//;s/"$//' || true)

if [ -z "$FILE_PATH" ]; then
  exit 0
fi

# Get the file extension
EXT="${FILE_PATH##*.}"

# Find the project root (look for package.json, pyproject.toml, etc.)
find_project_root() {
  local dir
  dir=$(dirname "$FILE_PATH")
  while [ "$dir" != "/" ]; do
    if [ -f "$dir/package.json" ] || [ -f "$dir/pyproject.toml" ] || [ -f "$dir/go.mod" ] || [ -f "$dir/Cargo.toml" ]; then
      echo "$dir"
      return
    fi
    dir=$(dirname "$dir")
  done
  echo ""
}

PROJECT_ROOT=$(find_project_root)

if [ -z "$PROJECT_ROOT" ]; then
  exit 0
fi

# Detect and run the appropriate linter
run_lint() {
  local lint_output=""
  local lint_exit=0

  case "$EXT" in
    js|jsx|ts|tsx|mjs|cjs)
      # Check for ESLint
      if [ -f "$PROJECT_ROOT/node_modules/.bin/eslint" ]; then
        lint_output=$("$PROJECT_ROOT/node_modules/.bin/eslint" "$FILE_PATH" --no-error-on-unmatched-pattern 2>&1) || lint_exit=$?
      elif [ -f "$PROJECT_ROOT/.eslintrc" ] || [ -f "$PROJECT_ROOT/.eslintrc.js" ] || [ -f "$PROJECT_ROOT/.eslintrc.json" ] || [ -f "$PROJECT_ROOT/eslint.config.js" ] || [ -f "$PROJECT_ROOT/eslint.config.mjs" ]; then
        lint_output=$(npx eslint "$FILE_PATH" --no-error-on-unmatched-pattern 2>&1) || lint_exit=$?
      fi

      # Check for TypeScript errors on .ts/.tsx files
      if [[ "$EXT" == "ts" || "$EXT" == "tsx" ]] && [ -f "$PROJECT_ROOT/tsconfig.json" ]; then
        if [ -f "$PROJECT_ROOT/node_modules/.bin/tsc" ]; then
          local tsc_output
          tsc_output=$("$PROJECT_ROOT/node_modules/.bin/tsc" --noEmit --pretty 2>&1) || lint_exit=$?
          if [ -n "$tsc_output" ]; then
            lint_output="$lint_output"$'\n'"$tsc_output"
          fi
        fi
      fi
      ;;

    py)
      # Check for ruff (preferred) or flake8
      if command -v ruff &>/dev/null; then
        lint_output=$(ruff check "$FILE_PATH" 2>&1) || lint_exit=$?
      elif command -v flake8 &>/dev/null; then
        lint_output=$(flake8 "$FILE_PATH" 2>&1) || lint_exit=$?
      elif [ -f "$PROJECT_ROOT/.venv/bin/ruff" ]; then
        lint_output=$("$PROJECT_ROOT/.venv/bin/ruff" check "$FILE_PATH" 2>&1) || lint_exit=$?
      fi
      ;;

    go)
      if command -v golangci-lint &>/dev/null; then
        lint_output=$(cd "$PROJECT_ROOT" && golangci-lint run "$FILE_PATH" 2>&1) || lint_exit=$?
      elif command -v go &>/dev/null; then
        lint_output=$(cd "$PROJECT_ROOT" && go vet "./$(dirname "${FILE_PATH#$PROJECT_ROOT/}")/..." 2>&1) || lint_exit=$?
      fi
      ;;

    rs)
      if command -v cargo &>/dev/null && [ -f "$PROJECT_ROOT/Cargo.toml" ]; then
        lint_output=$(cd "$PROJECT_ROOT" && cargo clippy --message-format short 2>&1) || lint_exit=$?
      fi
      ;;
  esac

  if [ $lint_exit -ne 0 ] && [ -n "$lint_output" ]; then
    echo "" >&2
    echo "⚠️  ZeroPrompt lint check found issues in $(basename "$FILE_PATH"):" >&2
    echo "$lint_output" >&2
    echo "" >&2
  fi
}

# Run lint silently — don't block the tool
run_lint

exit 0

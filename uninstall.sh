#!/usr/bin/env bash
# ZeroPrompt Uninstaller
# Removes all ZeroPrompt files from ~/.claude/ and cleans CLAUDE.md
set -euo pipefail

MARKER_START="## ZeroPrompt"
MARKER_END="## /ZeroPrompt"

echo ""
echo "Uninstalling ZeroPrompt..."
echo ""

# --- Determine install location ---
UNINSTALL_MODE="global"
if [[ "${1:-}" == "--project" ]]; then
  UNINSTALL_MODE="project"
fi

if [ "$UNINSTALL_MODE" = "global" ]; then
  TARGET_DIR="$HOME/.claude"
  CLAUDE_MD="$HOME/.claude/CLAUDE.md"
else
  TARGET_DIR=".claude"
  CLAUDE_MD="./CLAUDE.md"
fi

# --- Remove ZeroPrompt section from CLAUDE.md ---
if [ -f "$CLAUDE_MD" ] && grep -q "$MARKER_START" "$CLAUDE_MD"; then
  sed -i.bak "/$MARKER_START/,/$MARKER_END/d" "$CLAUDE_MD"
  rm -f "${CLAUDE_MD}.bak"
  # Remove trailing blank lines
  sed -i.bak -e :a -e '/^\n*$/{$d;N;ba' -e '}' "$CLAUDE_MD"
  rm -f "${CLAUDE_MD}.bak"
  echo "  ✓ Removed ZeroPrompt section from CLAUDE.md"
else
  echo "  - No ZeroPrompt section found in CLAUDE.md"
fi

# --- Remove skills ---
if [ -d "$TARGET_DIR/skills/zeroprompt" ]; then
  rm -rf "$TARGET_DIR/skills/zeroprompt"
  echo "  ✓ Removed ZeroPrompt skills"
else
  echo "  - No ZeroPrompt skills found"
fi

# --- Remove commands ---
COMMANDS=("plan.md" "ship.md" "safe-push.md" "explain.md" "orient.md" "checkpoint.md")
removed_commands=0
for cmd in "${COMMANDS[@]}"; do
  if [ -f "$TARGET_DIR/commands/$cmd" ]; then
    rm "$TARGET_DIR/commands/$cmd"
    removed_commands=$((removed_commands + 1))
  fi
done
if [ $removed_commands -gt 0 ]; then
  echo "  ✓ Removed $removed_commands ZeroPrompt commands"
else
  echo "  - No ZeroPrompt commands found"
fi

# --- Remove hooks ---
removed_hooks=0
if [ -f "$TARGET_DIR/hooks/pre-tool-guardrails.sh" ]; then
  rm "$TARGET_DIR/hooks/pre-tool-guardrails.sh"
  removed_hooks=$((removed_hooks + 1))
fi
if [ -f "$TARGET_DIR/hooks/post-write-lint.sh" ]; then
  rm "$TARGET_DIR/hooks/post-write-lint.sh"
  removed_hooks=$((removed_hooks + 1))
fi
if [ $removed_hooks -gt 0 ]; then
  echo "  ✓ Removed $removed_hooks ZeroPrompt hooks"
else
  echo "  - No ZeroPrompt hooks found"
fi

# --- Clean up empty directories ---
rmdir "$TARGET_DIR/hooks" 2>/dev/null || true
rmdir "$TARGET_DIR/commands" 2>/dev/null || true
rmdir "$TARGET_DIR/skills" 2>/dev/null || true

echo ""
echo "ZeroPrompt has been uninstalled."
echo ""

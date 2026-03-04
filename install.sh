#!/usr/bin/env bash
# ZeroPrompt Installer
# Installs ZeroPrompt globally (~/.claude/) or per-project (.claude/)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MARKER_START="## ZeroPrompt"
MARKER_END="## /ZeroPrompt"

# --- Banner ---
echo ""
echo "╔══════════════════════════════════════════╗"
echo "║         Installing ZeroPrompt            ║"
echo "║   Zero-prompt engineering for Claude Code ║"
echo "╚══════════════════════════════════════════╝"
echo ""

# --- Parse flags ---
INSTALL_MODE="global"
if [[ "${1:-}" == "--project" ]]; then
  INSTALL_MODE="project"
fi

if [ "$INSTALL_MODE" = "global" ]; then
  TARGET_DIR="$HOME/.claude"
else
  TARGET_DIR=".claude"
  echo "Installing in project mode: $(pwd)/.claude/"
fi

# --- Step 1: Create target directory ---
mkdir -p "$TARGET_DIR"
mkdir -p "$TARGET_DIR/skills/zeroprompt"
mkdir -p "$TARGET_DIR/commands"
mkdir -p "$TARGET_DIR/hooks"

# --- Step 2: Install global CLAUDE.md ---
CLAUDE_MD="$TARGET_DIR/../CLAUDE.md"
if [ "$INSTALL_MODE" = "project" ]; then
  CLAUDE_MD="./CLAUDE.md"
else
  CLAUDE_MD="$HOME/.claude/CLAUDE.md"
fi

# Check if ZeroPrompt section already exists
if [ -f "$CLAUDE_MD" ] && grep -q "$MARKER_START" "$CLAUDE_MD"; then
  echo "Updating existing ZeroPrompt section in CLAUDE.md..."
  # Remove old ZeroPrompt section
  sed -i.bak "/$MARKER_START/,/$MARKER_END/d" "$CLAUDE_MD"
  rm -f "${CLAUDE_MD}.bak"
fi

# Append ZeroPrompt section
echo "" >> "$CLAUDE_MD"
cat "$SCRIPT_DIR/global/CLAUDE.md" >> "$CLAUDE_MD"
echo "" >> "$CLAUDE_MD"
echo "$MARKER_END" >> "$CLAUDE_MD"
echo "  ✓ CLAUDE.md updated"

# --- Step 3: Copy skills ---
for skill_dir in "$SCRIPT_DIR/skills"/*/; do
  skill_name=$(basename "$skill_dir")
  mkdir -p "$TARGET_DIR/skills/zeroprompt/$skill_name"
  cp "$skill_dir/SKILL.md" "$TARGET_DIR/skills/zeroprompt/$skill_name/SKILL.md"
done
echo "  ✓ Skills installed (web-app, api-backend, firebase, database-ops, mobile, unknown-codebase)"

# --- Step 4: Copy commands ---
for cmd_file in "$SCRIPT_DIR/commands"/*.md; do
  cp "$cmd_file" "$TARGET_DIR/commands/"
done
echo "  ✓ Commands installed (plan, ship, safe-push, explain, orient, checkpoint)"

# --- Step 5: Copy hooks ---
cp "$SCRIPT_DIR/hooks/pre-tool-guardrails.sh" "$TARGET_DIR/hooks/"
cp "$SCRIPT_DIR/hooks/post-write-lint.sh" "$TARGET_DIR/hooks/"
chmod +x "$TARGET_DIR/hooks/pre-tool-guardrails.sh"
chmod +x "$TARGET_DIR/hooks/post-write-lint.sh"
echo "  ✓ Hooks installed (pre-tool-guardrails, post-write-lint)"

# --- Step 6: Copy settings ---
if [ "$INSTALL_MODE" = "project" ]; then
  cp "$SCRIPT_DIR/settings.json" "$TARGET_DIR/settings.json"
  echo "  ✓ Settings installed"
fi

# --- Post-install instructions ---
echo ""
echo "════════════════════════════════════════════"
echo ""
echo "ZeroPrompt installed. Claude Code is now safer and smarter."
echo ""
echo "Available commands:"
echo "  /plan [task]      — Create an implementation plan before coding"
echo "  /ship [feature]   — Safe shipping: lint, test, commit, push, PR template"
echo "  /safe-push        — Pre-push safety checklist"
echo "  /explain [code]   — Explain code, files, or commands in plain language"
echo "  /orient           — Run codebase orientation protocol"
echo "  /checkpoint       — Mid-task progress snapshot"
echo ""
echo "Safety guardrails are now active:"
echo "  • Direct push to main/master is blocked"
echo "  • Destructive commands (rm -rf, DROP TABLE) require confirmation"
echo "  • Secret/env files are protected from modification"
echo "  • Database migrations require explicit approval"
echo "  • Post-write lint checks run automatically"
echo ""
echo "════════════════════════════════════════════"
echo ""

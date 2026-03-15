#!/bin/bash
# setup-claude-md.sh - Inject/update madr-gen section in CLAUDE.md
# Usage: ./setup-claude-md.sh [project-dir] [adr-directory]
#
# Manages a marker block in CLAUDE.md:
#   <!-- madr-gen:setup:start -->
#   ...content...
#   <!-- madr-gen:setup:end -->
#
# If CLAUDE.md doesn't exist, creates it.
# If markers already exist, replaces the content between them.
# If CLAUDE.md exists without markers, appends the block.

PROJECT_DIR="${1:-$(pwd)}"
ADR_DIR="${2:-docs/decisions}"
CLAUDE_MD="$PROJECT_DIR/CLAUDE.md"

START_MARKER="<!-- madr-gen:setup:start -->"
END_MARKER="<!-- madr-gen:setup:end -->"

BLOCK="$START_MARKER
## [IMPORTANT] Architecture Decisions
Read \`${ADR_DIR}/README.md\` for the active ADR index before making architectural suggestions.
Before ending a session with significant architectural changes, run \`/madr\` to document decisions.
$END_MARKER"

if [ ! -f "$CLAUDE_MD" ]; then
  # No CLAUDE.md - create with the block
  echo "$BLOCK" > "$CLAUDE_MD"
  echo "Created $CLAUDE_MD with madr-gen setup block."
  exit 0
fi

if grep -q "$START_MARKER" "$CLAUDE_MD"; then
  # Markers exist - remove old block, then write new block in place
  # Step 1: Remove everything between markers (inclusive)
  awk '
    /<!-- madr-gen:setup:start -->/ { skip=1; next }
    /<!-- madr-gen:setup:end -->/   { skip=0; next }
    !skip { print }
  ' "$CLAUDE_MD" > "$CLAUDE_MD.tmp"
  # Step 2: Append the new block
  echo "$BLOCK" >> "$CLAUDE_MD.tmp"
  mv "$CLAUDE_MD.tmp" "$CLAUDE_MD"
  echo "Updated existing madr-gen setup block in $CLAUDE_MD."
else
  # CLAUDE.md exists but no markers - append
  echo "" >> "$CLAUDE_MD"
  echo "$BLOCK" >> "$CLAUDE_MD"
  echo "Appended madr-gen setup block to $CLAUDE_MD."
fi

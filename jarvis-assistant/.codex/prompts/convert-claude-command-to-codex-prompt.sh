#!/bin/bash
#
# Convert a Claude command markdown file into a Codex prompt markdown file.
#
# Usage:
#   ./.codex/prompts/convert-claude-command-to-codex-prompt.sh <input_md> <output_md>
#
# Notes:
# - Codex prompts are plain Markdown; we currently keep the file content identical.
# - Filename/path mapping is handled by sync-claude-to-codex-prompts.sh.
#

set -euo pipefail

if [ $# -ne 2 ]; then
  echo "Usage: $0 <input_md> <output_md>"
  exit 1
fi

INPUT_FILE="$1"
OUTPUT_FILE="$2"

if [ ! -f "$INPUT_FILE" ]; then
  echo "Error: Input file '$INPUT_FILE' does not exist"
  exit 1
fi

OUTPUT_DIR="$(dirname "$OUTPUT_FILE")"
mkdir -p "$OUTPUT_DIR"

# Copy with path fixups so Codex skills references point to .codex/skills
sed \
  -e 's|@\.claude/skills/|@.codex/skills/|g' \
  -e 's|`\.claude/skills/|`.codex/skills/|g' \
  -e 's|\.claude/skills/|.codex/skills/|g' \
  "$INPUT_FILE" > "$OUTPUT_FILE"

echo "Converted '$INPUT_FILE' -> '$OUTPUT_FILE'"

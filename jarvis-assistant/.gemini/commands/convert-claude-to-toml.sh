#!/bin/bash

# Convert Claude command files to TOML format for Gemini commands
# Usage: ./convert-claude-to-toml.sh <input_file> <output_file>

set -e

# Check arguments
if [ $# -ne 2 ]; then
    echo "Usage: $0 <input_file> <output_file>"
    echo "Example: $0 .claude/commands/kickoff/daily-notes.md .gemini/commands/daily-notes.toml"
    exit 1
fi

INPUT_FILE="$1"
OUTPUT_FILE="$2"

# Check if input file exists
if [ ! -f "$INPUT_FILE" ]; then
    echo "Error: Input file '$INPUT_FILE' does not exist"
    exit 1
fi

# Create output directory if it doesn't exist
OUTPUT_DIR=$(dirname "$OUTPUT_FILE")
mkdir -p "$OUTPUT_DIR"

# Extract description from frontmatter
DESCRIPTION=$(sed -n '/^---$/,/^---$/p' "$INPUT_FILE" | grep "^description:" | cut -d' ' -f2- | sed 's/^"//;s/"$//')

# If no description in frontmatter, use filename as fallback
if [ -z "$DESCRIPTION" ]; then
    DESCRIPTION=$(basename "$INPUT_FILE" .md | sed 's/-/ /g' | sed 's/\b\w/\u&/g')
fi

# Extract content after frontmatter
CONTENT=$(sed '1,/^---$/d; /^---$/,/^---$/d' "$INPUT_FILE")

# Replace $ARGUMENTS with {{args}}
CONTENT=$(echo "$CONTENT" | sed 's/\$ARGUMENTS/{{args}}/g')

# Use printf to properly escape the content for TOML
# This handles all necessary escaping automatically
ESCAPED_CONTENT=$(printf '%s\n' "$CONTENT" | sed 's/\\/\\\\/g; s/"/\\"/g')

# Create TOML output
cat > "$OUTPUT_FILE" << EOF
description = "$DESCRIPTION"
prompt = """
$ESCAPED_CONTENT
"""
EOF

echo "Converted '$INPUT_FILE' to '$OUTPUT_FILE'"
echo "Description: $DESCRIPTION"

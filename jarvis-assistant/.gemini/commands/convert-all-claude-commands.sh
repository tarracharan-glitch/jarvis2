#!/bin/bash

# Convert all Claude command files to TOML format for Gemini commands
# Usage: ./convert-all-claude-commands.sh

set -euo pipefail

CLAUDE_DIR=".claude/commands"
GEMINI_DIR=".gemini/commands"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONVERTER_SCRIPT="$SCRIPT_DIR/convert-claude-to-toml.sh"

CLAUDE_FILE="CLAUDE.md"
GEMINI_FILE="GEMINI.md"

echo "Starting conversion of all Claude commands to TOML format..."

# Check if converter script exists
if [ ! -f "$CONVERTER_SCRIPT" ]; then
    echo "Error: Converter script '$CONVERTER_SCRIPT' not found"
    exit 1
fi

# Sync CLAUDE.md to GEMINI.md
if [ -f "$CLAUDE_FILE" ]; then
    echo "Syncing $CLAUDE_FILE to $GEMINI_FILE..."
    
    # 1. Base copy and text replacement
    sed 's/Claude Code/Gemini CLI/g' "$CLAUDE_FILE" > "$GEMINI_FILE"

    # 2. Append Skills Section
    {
        echo ""
        echo "## Skills"
        echo ""
        echo "The following specialized skills are available."
        echo "**Instruction:** If you determine that a skill's description is relevant to your task, you must **read the skill file** located at \`.claude/skills/<Skill Name>.skill/SKILL.md\` to load the necessary instructions."
        echo "**Critical Instruction:** You must prioritize reading relevant skill files **before** performing generic directory listings or asking clarifying questions. If a user request matches a skill, load it immediately."
        echo ""
    } >> "$GEMINI_FILE"

    SKILLS_DIR=".claude/skills"
    if [ -d "$SKILLS_DIR" ]; then
        for skill_dir in "$SKILLS_DIR"/*.skill; do
            if [ -d "$skill_dir" ]; then
                skill_file="$skill_dir/SKILL.md"
                if [ -f "$skill_file" ]; then
                    # Extract name and description from frontmatter
                    name=$(grep "^name:" "$skill_file" | head -1 | sed 's/name: *//')
                    desc=$(grep "^description:" "$skill_file" | head -1 | sed 's/description: *//')
                    
                    # Fallback for name if missing
                    if [ -z "$name" ]; then
                        name=$(basename "$skill_dir" .skill)
                    fi
                    
                    echo "- **$name**:" >> "$GEMINI_FILE"
                    echo "  - $desc" >> "$GEMINI_FILE"
                fi
            fi
        done
    fi

    echo "Synced CLAUDE.md to GEMINI.md with Skills appended."
else
    echo "Warning: $CLAUDE_FILE not found, skipping sync."
fi

# Find all .md files in claude commands directory
find "$CLAUDE_DIR" -name "*.md" | while read -r input_file; do
    # Calculate relative path and output file
    relative_path="${input_file#$CLAUDE_DIR/}"
    output_file="$GEMINI_DIR/${relative_path%.md}.toml"
    
    echo "Converting: $input_file -> $output_file"
    
    # Run conversion
    "$CONVERTER_SCRIPT" "$input_file" "$output_file"
done

echo ""
echo "Conversion complete!"
echo "All files have been converted and placed in: $GEMINI_DIR"
echo ""
echo "Converted files:"
find "$GEMINI_DIR" -name "*.toml" | sort

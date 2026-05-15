#!/bin/bash

# create-claude-symlink.sh
# Creates a CLAUDE.md symlink to the primary task file if it doesn't exist
# Usage: create_claude_symlink "/path/to/task/dir"

create_claude_symlink() {
    local TASK_DIR="$1"

    if [ -z "$TASK_DIR" ] || [ ! -d "$TASK_DIR" ]; then
        return 1
    fi

    local CLAUDE_MD="$TASK_DIR/CLAUDE.md"

    # Skip if CLAUDE.md already exists (as file or symlink)
    if [ -e "$CLAUDE_MD" ] || [ -L "$CLAUDE_MD" ]; then
        return 0
    fi

    # Priority order: task.md, research.md, debugging.md
    local TARGET=""
    if [ -f "$TASK_DIR/task.md" ]; then
        TARGET="task.md"
    elif [ -f "$TASK_DIR/research.md" ]; then
        TARGET="research.md"
    elif [ -f "$TASK_DIR/debugging.md" ]; then
        TARGET="debugging.md"
    fi

    # Create symlink if target found
    if [ -n "$TARGET" ]; then
        ln -s "$TARGET" "$CLAUDE_MD" 2>/dev/null
    fi
}

# If script is executed directly (not sourced), run the function
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    create_claude_symlink "$1"
fi

#!/bin/bash

# link-doc-to-task.sh
# Links a document to task.md by appending @reference, or creates CLAUDE.md symlink if no task.md exists
# Usage: link_doc_to_task "/path/to/task/dir" "doc_filename.md"

# Source the symlink helper for fallback
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/create-claude-symlink.sh"

link_doc_to_task() {
    local TASK_DIR="$1"
    local DOC_FILENAME="$2"
    local PROJECT_ROOT="$3"

    if [ -z "$TASK_DIR" ] || [ ! -d "$TASK_DIR" ]; then
        return 1
    fi

    if [ -z "$DOC_FILENAME" ]; then
        return 1
    fi

    local TASK_MD="$TASK_DIR/task.md"

    # If task.md exists, append @reference to it
    if [ -f "$TASK_MD" ]; then
        # Compute project-relative path
        local REL_PATH="${TASK_DIR#$PROJECT_ROOT/}/${DOC_FILENAME}"
        local REF_LINE="@${REL_PATH}"
        
        # Check if reference already exists (check for the doc filename to avoid duplicates)
        if ! grep -Fq "$DOC_FILENAME" "$TASK_MD"; then
            # Append reference to end of task.md
            printf "\n%s\n" "$REF_LINE" >> "$TASK_MD"
        fi
        return 0
    fi

    # No task.md - create CLAUDE.md symlink for standalone doc
    create_claude_symlink "$TASK_DIR"
}

# If script is executed directly (not sourced), run the function
if [ "${BASH_SOURCE[0]}" = "${0}" ]; then
    link_doc_to_task "$1" "$2"
fi

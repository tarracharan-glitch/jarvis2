#!/bin/bash

# create-doc-base.sh
# Shared base logic for creating documentation files (debugging, research, etc.)
# This script is meant to be sourced, not executed directly.

# Required variables that must be set before calling create_doc:
#   DOC_TYPE          - e.g., "debugging", "research"
#   DOC_FILENAME      - e.g., "debugging.md", "research.md"
#   DOC_SECTION_LABEL - e.g., "Debugging", "Research"
#   DEFAULT_TITLE     - e.g., "Debugging Notes", "Research Notes"
#   TEMPLATE          - Full path to the template file
#   DIR_PREFIX        - e.g., "debug", "research" (for standalone task dirs)
#   REPLACEMENTS_EXTRA - Array of additional template replacements (optional)

# Use PROJECT_ROOT from the calling script (it must be set before sourcing this file)
# Fall back to computing it if not set
if [ -z "${PROJECT_ROOT:-}" ]; then
    _BASE_SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    PROJECT_ROOT="$(cd "$_BASE_SCRIPT_DIR/../../.." && pwd)"
fi

TASKS_DIR="$PROJECT_ROOT/tasks"
NOTES_DIR="$PROJECT_ROOT/notes"
DAILY_TEMPLATE="$PROJECT_ROOT/.specify/templates/daily-note-template.md"

# Source helpers
_LIB_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$_LIB_DIR/link-doc-to-task.sh"

DEFAULT_COMMENT="<!-- Agent will fill this through dialogue with user -->"

fatal() {
    echo "$1" >&2
    exit 1
}

escape_sed() {
    printf '%s' "$1" | sed 's/[\/&]/\\&/g'
}

ensure_daily_note() {
    local daily_date="$1"
    local task_link="$2"
    local daily_note="$NOTES_DIR/daily_${daily_date}.md"

    mkdir -p "$NOTES_DIR"

    if [ ! -f "$daily_note" ]; then
        if [ -f "$DAILY_TEMPLATE" ]; then
            cp "$DAILY_TEMPLATE" "$daily_note"
            sed -i '' "s/{DATE}/$daily_date/g" "$daily_note"
            sed -i '' "s/{TIME}/$(date +%H:%M)/g" "$daily_note"
        else
            cat > "$daily_note" << EOF
# Daily Notes - $(date +%Y-%m-%d)

## ⚙️ Work

- ${task_link}

---

EOF
            return
        fi
    fi

    if ! grep -q "^## ⚙️ Work$" "$daily_note"; then
        printf "\n## ⚙️ Work\n\n" >> "$daily_note"
    fi

    if ! grep -Fq "$task_link" "$daily_note"; then
        local tmp_note
        tmp_note=$(mktemp)
        awk -v link="- $task_link" '
            /^## ⚙️ Work$/ {
                print $0
                print ""
                print link
                next
            }
            { print $0 }
        ' "$daily_note" > "$tmp_note" && mv "$tmp_note" "$daily_note"
    fi
}

update_meta_with_doc() {
    local meta_file="$1"
    local key="$2"
    local value="$3"

    if [ ! -f "$meta_file" ]; then
        return
    fi

    local tmp_file
    tmp_file="$(mktemp)"
    if command -v jq >/dev/null 2>&1; then
        jq ". + {\"$key\": \"$value\", \"${key}_created_at\": \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"}" "$meta_file" > "$tmp_file"
    else
        sed 's/}$/,\n  "'"$key"'"': "'"${value//\/\\/}""'",\n  "'"${key}_created_at"'"': "'"$(date -u +%Y-%m-%dT%H:%M:%SZ)""'"\n}/' "$meta_file" > "$tmp_file"
    fi
    mv "$tmp_file" "$meta_file"
}

fill_template() {
    local file_path="$1"
    local array_name="$2"
    local replacements=("${!array_name}")

    for entry in "${replacements[@]}"; do
        local placeholder="${entry%%=*}"
        local value="${entry#*=}"
        sed -i '' "s/{$placeholder}/$(escape_sed "$value")/g" "$file_path"
    done
}

# Main function to create a document
# Usage: create_doc "$@"
create_doc() {
    local CURRENT_DIR="$(pwd)"
    local IS_IN_TASK_DIR=0
    local TASK_DIR=""
    local INPUT_TITLE=""
    local DATE_HINT=""

    # Check if we're in a task directory
    if [[ "$CURRENT_DIR" == *"/tasks/"* ]] && [ -f "$CURRENT_DIR/meta.json" ]; then
        IS_IN_TASK_DIR=1
        TASK_DIR="$CURRENT_DIR"
        INPUT_TITLE="${1:-}"
        DATE_HINT=""
    else
        # Not in task directory - parse arguments
        local ARG1="${1:-}"
        local ARG2="${2:-}"
        DATE_HINT="${3:-}"

        if [ -z "$ARG1" ]; then
            fatal "{\"error\": \"No input provided.\", \"usage\": \"./$DOC_TYPE.sh <topic> [date] OR ./$DOC_TYPE.sh <task-id> <topic> [date]\"}"
        fi

        # Try to find existing task by ARG1 (could be task-id/slug)
        local SEARCH_PATH="$TASKS_DIR"
        if [ -n "$DATE_HINT" ]; then
            SEARCH_PATH="$TASKS_DIR/$DATE_HINT"
        fi

        if [ -d "$SEARCH_PATH" ]; then
            # Try to find by exact ID or slug
            local FOUND_DIR=$(find "$SEARCH_PATH" -maxdepth 2 -type d -name "${ARG1}-*" -print -quit 2>/dev/null)
            if [ -z "$FOUND_DIR" ]; then
                FOUND_DIR=$(find "$SEARCH_PATH" -maxdepth 2 -type d -name "*${ARG1}*" -print -quit 2>/dev/null)
            fi

            if [ -n "$FOUND_DIR" ] && [ -f "$FOUND_DIR/meta.json" ]; then
                # Found existing task - attach to it
                TASK_DIR="$FOUND_DIR"
                INPUT_TITLE="$ARG2"
            fi
        fi

        # If no existing task found, create new standalone task
        if [ -z "$TASK_DIR" ]; then
            # Generate Date and ID
            local DATE=$(date +%Y-%m-%d)

            local ID=1
            if [ -d "$TASKS_DIR/$DATE" ]; then
                local EXISTING_COUNT=$(find "$TASKS_DIR/$DATE" -maxdepth 1 -type d -name '[0-9][0-9][0-9]-*' | wc -l | tr -d ' ')
                ID=$((EXISTING_COUNT + 1))
            fi
            ID=$(printf "%03d" $ID)

            # Use ARG1 as topic for new task
            INPUT_TITLE="$ARG1"
            local SLUG=$(echo "$ARG1" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-//' | sed 's/-$//')

            TASK_DIR="$TASKS_DIR/$DATE/${ID}-${DIR_PREFIX}-${SLUG}"
            mkdir -p "$TASK_DIR"

            # Create meta.json
            local META_FILE="$TASK_DIR/meta.json"
            jq -n \
                --arg created_at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
                --arg date "$DATE" \
                --arg task_id "$ID" \
                --arg task_name "${DOC_SECTION_LABEL}: $ARG1" \
                --arg task_slug "${DIR_PREFIX}-$SLUG" \
                --arg task_dir "$TASK_DIR" \
                --arg daily_note "$NOTES_DIR/daily_$DATE.md" \
                '{
                    created_at: $created_at,
                    date: $date,
                    task_id: $task_id,
                    task_name: $task_name,
                    task_slug: $task_slug,
                    task_dir: $task_dir,
                    daily_note: $daily_note
                }' > "$META_FILE"
        fi
    fi

    # Validate TASK_DIR exists
    if [ ! -d "$TASK_DIR" ]; then
        fatal "{\"error\": \"Failed to determine or create task directory.\"}"
    fi

    [ -f "$TEMPLATE" ] || fatal "{\"error\": \"Template missing\", \"template\": \"$TEMPLATE\"}"

    local META_FILE="$TASK_DIR/meta.json"
    local TASK_PARENT="$(basename "$(dirname "$TASK_DIR")")"
    local DAILY_NOTE_DATE="$TASK_PARENT"
    local TASK_BASENAME="$(basename "$TASK_DIR")"
    local DOC_FILE="$TASK_DIR/$DOC_FILENAME"

    if [ -f "$DOC_FILE" ]; then
        jq -n --arg warning "${DOC_FILENAME} already exists" --arg file "$DOC_FILE" \
            '{warning: $warning, file: $file}' >&2
    else
        cp "$TEMPLATE" "$DOC_FILE"

        local NOTE_TITLE
        if [ -n "$INPUT_TITLE" ]; then
            NOTE_TITLE="$INPUT_TITLE"
        else
            NOTE_TITLE="$DEFAULT_TITLE"
        fi

        # Check if task.md exists for related links
        local RELATED_LIST="- [[daily_${DAILY_NOTE_DATE}]]"
        if [ -f "$TASK_DIR/task.md" ]; then
            RELATED_LIST="- [[task]]\n- [[daily_${DAILY_NOTE_DATE}]]"
        fi

        local SLUG_PART="${TASK_BASENAME#*-}"
        if [ "$SLUG_PART" = "$TASK_BASENAME" ]; then
            SLUG_PART="$TASK_BASENAME"
        fi
        local TAGS="$DOC_TYPE, $SLUG_PART"

        # Base replacements
        local REPLACEMENTS=(
            "DOCUMENT_TITLE=${DOC_SECTION_LABEL}: $NOTE_TITLE"
            "DATE=$(date +%Y-%m-%d)"
            "DAILY_NOTE_DATE=$DAILY_NOTE_DATE"
            "RELATED=$RELATED_LIST"
            "TAGS=$TAGS"
        )

        # Add extra replacements if provided
        if [ ${#REPLACEMENTS_EXTRA[@]} -gt 0 ]; then
            REPLACEMENTS+=("${REPLACEMENTS_EXTRA[@]}")
        fi

        fill_template "$DOC_FILE" "REPLACEMENTS[@]"
    fi

    # Link doc to task.md (or create CLAUDE.md symlink for standalone)
    link_doc_to_task "$TASK_DIR" "$DOC_FILENAME" "$PROJECT_ROOT"

    # Update Daily Note & Meta
    local DAILY_NOTE_LINK="[[${TASK_PARENT}/${TASK_BASENAME}/${DOC_TYPE}]]"
    ensure_daily_note "$TASK_PARENT" "$DAILY_NOTE_LINK"
    local DAILY_NOTE_PATH="$NOTES_DIR/daily_${TASK_PARENT}.md"

    if [ -f "$META_FILE" ]; then
        update_meta_with_doc "$META_FILE" "${DOC_TYPE}_file" "$DOC_FILE"
    fi

    jq -n \
        --arg task_dir "$TASK_DIR" \
        --arg doc_file "$DOC_FILE" \
        --arg daily_note "$DAILY_NOTE_PATH" \
        --arg doc_type "${DOC_TYPE}_file" \
        '{success: true, task_dir: $task_dir, ($doc_type): $doc_file, daily_note: $daily_note}'
}

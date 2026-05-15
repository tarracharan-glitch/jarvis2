#!/bin/bash
set -euo pipefail

# Script to create a simple task (task.md).
# Usage:
#   ./create-task.sh <task-name> ["Title"] [date]
#   - Creates a new task directory structure with minimal task.md

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
TEMPLATE="$PROJECT_ROOT/.specify/templates/task-template.md"
TASKS_DIR="$PROJECT_ROOT/tasks"
NOTES_DIR="$PROJECT_ROOT/notes"
DAILY_TEMPLATE="$PROJECT_ROOT/.specify/templates/daily-note-template.md"

# Source helper for CLAUDE.md symlink creation
source "$SCRIPT_DIR/lib/create-claude-symlink.sh"

DOC_TYPE="task"
DOC_FILENAME="task.md"
DEFAULT_TITLE="Task"

fatal() {
  echo "$1" >&2
  exit 1
}

escape_sed() {
  printf '%s' "$1" | sed 's/[\/&]/\\&/g' | tr -d '\n'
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
      # Use awk to insert the link after "## ⚙️ Work"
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
  local nl=

  for entry in "${replacements[@]}"; do
      local placeholder="${entry%%=*}"
      local value="${entry#*=}"

      # Escape backslashes first
      local escaped="${value//\\/\\\\}"
      # Escape slashes
      escaped="${escaped//\//\\/}"
      # Escape ampersands
      escaped="${escaped//&/\\&}"
      # Escape newlines (replace with literal \n for sed)
      escaped="${escaped//$nl/\\n}"

      sed -i '' "s/{$placeholder}/$escaped/g" "$file_path"
  done
}

# --- Main Logic ---

INPUT_SLUG="${1:-}"
INPUT_TITLE="${2:-}"
DATE_HINT="${3:-}"

if [ -z "$INPUT_SLUG" ]; then
     fatal "{\"error\": \"No task name provided.\", \"usage\": \"./create-task.sh <task-name> [title] [date]\"}"
fi

TASK_DIR=""

# 1. Try to find existing task directory
SEARCH_PATH="$TASKS_DIR"
if [ -n "$DATE_HINT" ]; then
    SEARCH_PATH="$TASKS_DIR/$DATE_HINT"
fi

if [ -d "$SEARCH_PATH" ]; then
    # Try to find by exact ID or slug
    FOUND_DIR=$(find "$SEARCH_PATH" -maxdepth 2 -type d -name "${INPUT_SLUG}-*" -print -quit)
    if [ -z "$FOUND_DIR" ]; then
        FOUND_DIR=$(find "$SEARCH_PATH" -maxdepth 2 -type d -name "*${INPUT_SLUG}*" -print -quit)
    fi

    if [ -n "$FOUND_DIR" ]; then
        TASK_DIR="$FOUND_DIR"
    fi
fi

# 2. If not found, Create New Task Structure
if [ -z "$TASK_DIR" ]; then
    # Generate Date and ID
    DATE=$(date +%Y-%m-%d)

    ID=1
    if [ -d "$TASKS_DIR/$DATE" ]; then
        EXISTING_COUNT=$(find "$TASKS_DIR/$DATE" -maxdepth 1 -type d -name '[0-9][0-9][0-9]-*' | wc -l | tr -d ' ')
        ID=$((EXISTING_COUNT + 1))
    fi
    ID=$(printf "%03d" $ID)

    # Slugify input
    SLUG=$(echo "$INPUT_SLUG" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-//' | sed 's/-$//')

    TASK_DIR="$TASKS_DIR/$DATE/${ID}-${SLUG}"
    mkdir -p "$TASK_DIR"

    # Create meta.json
    META_FILE="$TASK_DIR/meta.json"
    jq -n \
        --arg created_at "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
        --arg date "$DATE" \
        --arg task_id "$ID" \
        --arg task_name "$INPUT_SLUG" \
        --arg task_slug "$SLUG" \
        --arg task_dir "$TASK_DIR" \
        --arg task_file "$TASK_DIR/task.md" \
        --arg daily_note "$NOTES_DIR/daily_$DATE.md" \
        '{
            created_at: $created_at,
            date: $date,
            task_id: $task_id,
            task_name: $task_name,
            task_slug: $task_slug,
            task_dir: $task_dir,
            task_file: $task_file,
            daily_note: $daily_note
        }' > "$META_FILE"
fi

# Validating TASK_DIR
if [ ! -d "$TASK_DIR" ]; then
    fatal "{\"error\": \"Failed to determine or create task directory.\"}"
fi

META_FILE="$TASK_DIR/meta.json"
DOC_FILE="$TASK_DIR/$DOC_FILENAME"

if [ -f "$DOC_FILE" ]; then
    # Ensure we output success even if file exists, pointing to it
    jq -n --arg warning "${DOC_FILENAME} already exists" --arg file "$DOC_FILE" --arg task_dir "$TASK_DIR" \
        '{warning: $warning, file: $file, task_dir: $task_dir}' >&2
else
    if [ ! -f "$TEMPLATE" ]; then
        fatal "{\"error\": \"Template missing\", \"template\": \"$TEMPLATE\"}"
    fi

    cp "$TEMPLATE" "$DOC_FILE"

    TASK_BASENAME="$(basename "$TASK_DIR")"
    TASK_PARENT="$(basename "$(dirname "$TASK_DIR")")"

    if [ -n "$INPUT_TITLE" ]; then
        NOTE_TITLE="$INPUT_TITLE"
    else
        NOTE_TITLE="$DEFAULT_TITLE"
    fi

    SLUG_PART="${TASK_BASENAME#*-}"
    if [ "$SLUG_PART" = "$TASK_BASENAME" ]; then
        SLUG_PART="$TASK_BASENAME"
    fi

    REPLACEMENTS=(
        "TASK_TITLE=$NOTE_TITLE"
        "CREATED_AT=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
        "DAILY_NOTE_DATE=$TASK_PARENT"
        "TASK_SLUG=$SLUG_PART"
    )
    fill_template "$DOC_FILE" "REPLACEMENTS[@]"
fi

# Create CLAUDE.md symlink if it doesn't exist
create_claude_symlink "$TASK_DIR"

# Update Daily Note & Meta
TASK_BASENAME="$(basename "$TASK_DIR")"
TASK_PARENT="$(basename "$(dirname "$TASK_DIR")")"

# Get task title for daily note (use provided title or derive from slug)
if [ -n "$INPUT_TITLE" ]; then
    TASK_TITLE_FOR_LINK="$INPUT_TITLE"
else
    # Convert slug to title case
    SLUG_PART="${TASK_BASENAME#*-}"
    TASK_TITLE_FOR_LINK=$(echo "$SLUG_PART" | sed 's/-/ /g' | awk '{for(i=1;i<=NF;i++) $i=toupper(substr($i,1,1)) tolower(substr($i,2))}1')
fi

# Format: [ ] <TaskName> [[<TaskDir>]]
DAILY_NOTE_LINK="[ ] ${TASK_TITLE_FOR_LINK} [[${TASK_PARENT}/${TASK_BASENAME}/task]]"

ensure_daily_note "$TASK_PARENT" "$DAILY_NOTE_LINK"
DAILY_NOTE_PATH="$NOTES_DIR/daily_${TASK_PARENT}.md"

if [ -f "$META_FILE" ]; then
    update_meta_with_doc "$META_FILE" "${DOC_TYPE}_file" "$DOC_FILE"
fi

jq -n \
    --arg task_dir "$TASK_DIR" \
    --arg doc_file "$DOC_FILE" \
    --arg daily_note "$DAILY_NOTE_PATH" \
    --arg doc_type "${DOC_TYPE}_file" \
    '{success: true, task_dir: $task_dir, ($doc_type): $doc_file, daily_note: $daily_note}'

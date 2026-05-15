#!/usr/bin/env bash
set -euo pipefail

# Usage: create-meeting-note.sh "Meeting Title" [YYYY-MM-DD]
# Creates notes/meetings/YYYY-MM-DD_meeting_title.md from template if it doesn't exist.

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
MEETINGS_DIR="$ROOT_DIR/notes/meetings"
TEMPLATE="$ROOT_DIR/.specify/templates/meeting-note-template.md"

MEETING_TITLE="${1:-}"
if [[ -z "${MEETING_TITLE}" ]]; then
  echo "{\"error\": \"Meeting title is required\", \"usage\": \"create-meeting-note.sh \\\"Meeting Title\\\" [YYYY-MM-DD]\"}"
  exit 1
fi

DATE_ARG="${2:-}"
if [[ -z "${DATE_ARG}" ]]; then
  NOTE_DATE=$(date +%Y-%m-%d)
else
  # Convert YYYYMMDD to YYYY-MM-DD if provided in old format
  if [[ "$DATE_ARG" =~ ^[0-9]{8}$ ]]; then
    NOTE_DATE="${DATE_ARG:0:4}-${DATE_ARG:4:2}-${DATE_ARG:6:2}"
  else
    NOTE_DATE="$DATE_ARG"
  fi
fi

# Create safe filename from title (lowercase, replace spaces with underscores, remove special chars)
SAFE_TITLE=$(echo "$MEETING_TITLE" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9 ]//g' | tr ' ' '_' | sed 's/_\+/_/g' | sed 's/^_//;s/_$//')

mkdir -p "$MEETINGS_DIR"
TARGET_FILE="$MEETINGS_DIR/${NOTE_DATE}_${SAFE_TITLE}.md"

if [[ ! -f "$TEMPLATE" ]]; then
  echo "{\"error\": \"Template not found\", \"template\": \"$TEMPLATE\"}"
  exit 1
fi

if [[ -f "$TARGET_FILE" ]]; then
  echo "{\"success\": true, \"created\": false, \"file\": \"$TARGET_FILE\"}"
  exit 0
fi

cp "$TEMPLATE" "$TARGET_FILE"

# Replace placeholders
SED_INPLACE() { sed -i '' "$1" "$TARGET_FILE"; }
SED_INPLACE "s/{TITLE}/$MEETING_TITLE/g"
SED_INPLACE "s/{DATE}/$NOTE_DATE/g"
CURRENT_TIME=$(date +%H:%M)
SED_INPLACE "s/{TIME}/$CURRENT_TIME/g"

# Link to daily note
DAILY_NOTE="$ROOT_DIR/notes/daily_${NOTE_DATE}.md"
DAILY_NOTE_SCRIPT="$ROOT_DIR/.specify/scripts/create-daily-note.sh"

# Create daily note if it doesn't exist
if [[ ! -f "$DAILY_NOTE" ]] && [[ -f "$DAILY_NOTE_SCRIPT" ]]; then
  "$DAILY_NOTE_SCRIPT" "$NOTE_DATE" > /dev/null 2>&1
fi

# Add link to daily note if it exists
if [[ -f "$DAILY_NOTE" ]]; then
  # Check if Change Log section exists
  if grep -q "## 📊 Change Log" "$DAILY_NOTE"; then
    # Append link at the end of the file
    echo "- [$CURRENT_TIME] User created meeting note [[meetings/${NOTE_DATE}_${SAFE_TITLE}]]" >> "$DAILY_NOTE"
  fi
fi

echo "{\"success\": true, \"created\": true, \"file\": \"$TARGET_FILE\", \"daily_note_updated\": true}"

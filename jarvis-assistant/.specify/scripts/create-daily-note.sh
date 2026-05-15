#!/usr/bin/env bash
set -euo pipefail

# Usage: create-daily-note.sh [YYYY-MM-DD]
# Creates notes/daily_YYYY-MM-DD.md from template if it doesn't exist.

ROOT_DIR=$(cd "$(dirname "$0")/../.." && pwd)
NOTES_DIR="$ROOT_DIR/notes"
TEMPLATE="$ROOT_DIR/.specify/templates/daily-note-template.md"

DATE_ARG="${1:-}"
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

mkdir -p "$NOTES_DIR"
TARGET_FILE="$NOTES_DIR/daily_${NOTE_DATE}.md"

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
SED_INPLACE "s/{DATE}/$NOTE_DATE/g"
SED_INPLACE "s/{TIME}/$(date +%H:%M)/g"

echo "{\"success\": true, \"created\": true, \"file\": \"$TARGET_FILE\"}"

#!/bin/bash
#
# Sync .claude/commands/*.md into .codex/prompts/*.md so Codex prompts stay aligned.
#
# Defaults:
# - Overwrites existing .codex/prompts files that have a Claude source counterpart
# - Does not delete Codex-only prompts (e.g., kickoff-spec.md)
#
# Usage:
#   ./.codex/prompts/sync-claude-to-codex-prompts.sh [--dry-run] [--no-overwrite]
#

set -euo pipefail

CLAUDE_DIR=".claude/commands"
CODEX_DIR=".codex/prompts"
CLAUDE_SKILLS_DIR=".claude/skills"
CODEX_SKILLS_DIR=".codex/skills"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONVERTER_SCRIPT="$SCRIPT_DIR/convert-claude-command-to-codex-prompt.sh"
CLAUDE_FILE="CLAUDE.md"
AGENTS_FILE="AGENTS.md"

DRY_RUN=false
NO_OVERWRITE=false
EXCLUDES=(
  "c-create-command.md"
)

is_excluded() {
  local name="$1"
  for ex in "${EXCLUDES[@]}"; do
    if [ "$name" = "$ex" ]; then
      return 0
    fi
  done
  return 1
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --no-overwrite)
      NO_OVERWRITE=true
      shift
      ;;
    -h|--help)
      echo "Usage: $0 [--dry-run] [--no-overwrite]"
      exit 0
      ;;
    *)
      echo "Unknown argument: $1"
      echo "Usage: $0 [--dry-run] [--no-overwrite]"
      exit 1
      ;;
  esac
done

if [ ! -d "$CLAUDE_DIR" ]; then
  echo "Error: '$CLAUDE_DIR' not found"
  exit 1
fi

if [ ! -f "$CONVERTER_SCRIPT" ]; then
  echo "Error: Converter script '$CONVERTER_SCRIPT' not found"
  exit 1
fi

echo "Syncing Claude commands -> Codex prompts"
echo "  Source: $CLAUDE_DIR"
echo "  Dest:   $CODEX_DIR"
echo ""

# Sync CLAUDE.md -> AGENTS.md with wording update
if [ -f "$CLAUDE_FILE" ]; then
  if [ "$DRY_RUN" = true ]; then
    echo "Would sync $CLAUDE_FILE -> $AGENTS_FILE (replace 'Claude Code' -> 'Codex CLI')"
  else
    echo "Syncing $CLAUDE_FILE -> $AGENTS_FILE (replace 'Claude Code' -> 'Codex CLI')"
    tmp_file="$(mktemp)"
    sed 's/Claude Code/Codex CLI/g' "$CLAUDE_FILE" > "$tmp_file"
    mv "$tmp_file" "$AGENTS_FILE"
  fi
else
  echo "Warning: $CLAUDE_FILE not found, skipping AGENTS.md sync."
fi
echo ""

# Sync Claude skills -> Codex skills (overwrite, delete removed, but preserve .system)
if [ -d "$CLAUDE_SKILLS_DIR" ]; then
  if [ "$DRY_RUN" = true ]; then
    echo "Would sync skills: $CLAUDE_SKILLS_DIR -> $CODEX_SKILLS_DIR (rsync --delete, excluding .system)"
  else
    echo "Syncing skills: $CLAUDE_SKILLS_DIR -> $CODEX_SKILLS_DIR (rsync --delete, excluding .system)"
    mkdir -p "$CODEX_SKILLS_DIR"
    rsync -a --delete --exclude='.system' "$CLAUDE_SKILLS_DIR"/ "$CODEX_SKILLS_DIR"/
  fi
else
  echo "Warning: $CLAUDE_SKILLS_DIR not found, skipping skills sync."
fi
echo ""

find "$CLAUDE_DIR" -name "*.md" | while read -r input_file; do
  relative_path="${input_file#$CLAUDE_DIR/}"
  base_name="$(basename "$relative_path")"

  if is_excluded "$base_name"; then
    echo "Skipping (excluded): $input_file"
    continue
  fi

  output_name=""
  if [[ "$relative_path" == kickoff/* ]]; then
    base="$(basename "$relative_path" .md)"
    if [ "$base" = "debug" ]; then
      base="debugging"
    fi
    output_name="kickoff-$base.md"
  else
    output_name="$(basename "$relative_path")"
  fi

  output_file="$CODEX_DIR/$output_name"

  if [ -f "$output_file" ] && [ "$NO_OVERWRITE" = true ]; then
    echo "Skipping (exists): $output_file"
    continue
  fi

  if [ "$DRY_RUN" = true ]; then
    echo "Would sync: $input_file -> $output_file"
    continue
  fi

  echo "Syncing: $input_file -> $output_file"
  "$CONVERTER_SCRIPT" "$input_file" "$output_file"
done

echo ""
echo "Done."

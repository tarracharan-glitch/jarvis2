#!/bin/bash
set -euo pipefail

# Script to create debugging notes.
# Usage:
#   1. Create new debugging task: ./create-debugging.sh "symptom-summary" [date]
#   2. Attach to existing task: ./create-debugging.sh <task-id/slug> "symptom-summary" [date]
#   3. Inside task directory: ./create-debugging.sh "symptom-summary"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Configuration for debugging documents
DOC_TYPE="debugging"
DOC_FILENAME="debugging.md"
DOC_SECTION_LABEL="Debugging"
DEFAULT_TITLE="Debugging Notes"
DIR_PREFIX="debug"
TEMPLATE="$PROJECT_ROOT/.specify/templates/debugging-template.md"

# Template-specific placeholders
REPLACEMENTS_EXTRA=(
    "SYMPTOMS=<!-- Agent will fill this through dialogue with user -->"
    "INVESTIGATION=<!-- Agent will fill this through dialogue with user -->"
    "FIX=<!-- Agent will fill this through dialogue with user -->"
    "FOLLOW_UPS=<!-- Agent will fill this through dialogue with user -->"
)

# Source base script and run
source "$SCRIPT_DIR/lib/create-doc-base.sh"
create_doc "$@"

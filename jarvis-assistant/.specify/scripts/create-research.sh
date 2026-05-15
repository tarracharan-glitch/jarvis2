#!/bin/bash
set -euo pipefail

# Script to create research notes.
# Usage:
#   1. Create new research task: ./create-research.sh "research-topic" [date]
#   2. Attach to existing task: ./create-research.sh <task-id/slug> "research-topic" [date]
#   3. Inside task directory: ./create-research.sh "research-topic"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

# Configuration for research documents
DOC_TYPE="research"
DOC_FILENAME="research.md"
DOC_SECTION_LABEL="Research"
DEFAULT_TITLE="Research Notes"
DIR_PREFIX="research"
TEMPLATE="$PROJECT_ROOT/.specify/templates/research-template.md"

# Template-specific placeholders
REPLACEMENTS_EXTRA=(
    "OBJECTIVE=<!-- Agent will fill this through dialogue with user -->"
    "FINDINGS=<!-- Agent will fill this through dialogue with user -->"
    "OPEN_QUESTIONS=<!-- Agent will fill this through dialogue with user -->"
    "NEXT_STEPS=<!-- Agent will fill this through dialogue with user -->"
)

# Source base script and run
source "$SCRIPT_DIR/lib/create-doc-base.sh"
create_doc "$@"

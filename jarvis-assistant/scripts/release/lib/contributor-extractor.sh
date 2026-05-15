#!/bin/bash
# Contributor Extractor - Extract unique contributors from release commits

set -e

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/lib/utils.sh"

# Check required commands
check_required_commands gh jq || exit 1

# Check GitHub authentication
check_gh_auth || exit 1

# Parse arguments
REPO_SCAN_FILE="$1"

log_info "Extracting contributors from releases..." >&2

# If repo scan file provided, read from it; otherwise scan now
if [ -n "$REPO_SCAN_FILE" ] && [ -f "$REPO_SCAN_FILE" ]; then
    log_info "Reading repository scan from: $REPO_SCAN_FILE" >&2
    scan_data=$(cat "$REPO_SCAN_FILE")
else
    log_info "No scan file provided, scanning repositories now..." >&2
    scan_output=$("$LIB_DIR/repo-scanner.sh")
    scan_data=$(echo "$scan_output" | tail -n +2)
fi

# Extract repositories with changes
repos_with_changes=$(echo "$scan_data" | jq -c '.repositories[] | select(.has_changes)')

if [ -z "$repos_with_changes" ]; then
    log_warning "No repositories with changes found" >&2
    echo '{"contributors_by_repo": {}, "all_contributors": []}'
    exit 0
fi

# Initialize JSON object for contributors by repo
contributors_by_repo="{}"

# Process each repository
while IFS= read -r repo_data; do
    repo_name=$(echo "$repo_data" | jq -r '.name')
    repo_full=$(echo "$repo_data" | jq -r '"\(.org)/\(.repo)"')
    commits=$(echo "$repo_data" | jq -c '.commits')

    log_info "Extracting contributors from $repo_name..." >&2

    # Extract unique authors from commits
    authors=$(echo "$commits" | jq -r '.[].author' | sort -u)

    # Build contributors array with display names
    contributors_json="[]"

    while IFS= read -r author; do
        if [ -z "$author" ]; then
            continue
        fi

        # Try to get display name from mapping, fallback to commit author name
        display_name=$(get_display_name "$author")

        contributor=$(jq -n \
            --arg github "$author" \
            --arg name "$display_name" \
            '{
                github_username: $github,
                display_name: $name
            }')

        contributors_json=$(echo "$contributors_json" | jq --argjson contrib "$contributor" '
            if any(.[]; .github_username == $contrib.github_username) then
                .
            else
                . += [$contrib]
            end
        ')
    done <<< "$authors"

    # Add to contributors_by_repo
    contributors_by_repo=$(echo "$contributors_by_repo" | jq \
        --arg repo "$repo_name" \
        --argjson contribs "$contributors_json" \
        '.[$repo] = $contribs')

    contributor_count=$(echo "$contributors_json" | jq 'length')
    log_success "$repo_name: Found $contributor_count unique contributor(s)" >&2

done <<< "$repos_with_changes"

# Extract all unique contributors across all repos
all_contributors=$(echo "$contributors_by_repo" | jq '[
    .[] | .[]
] | unique_by(.github_username) | sort_by(.display_name)')

total_contributors=$(echo "$all_contributors" | jq 'length')

# Build final output
output=$(jq -n \
    --argjson by_repo "$contributors_by_repo" \
    --argjson all "$all_contributors" \
    --arg extracted_at "$(date --iso-8601=seconds)" \
    --argjson total "$total_contributors" \
    '{
        extracted_at: $extracted_at,
        total_unique_contributors: $total,
        contributors_by_repo: $by_repo,
        all_contributors: $all
    }')

# Validate JSON
if ! validate_json "$output"; then
    log_error "Generated invalid JSON output" >&2
    exit 1
fi

# Write to output file
output_file=$(write_output "contributors-$(date +"%Y%m%d-%H%M%S").json" "$output" 2>&2)

# Output results: file path for tracking, JSON for piping
echo "$output_file"
echo "$output"

log_success "Extracted $total_contributors unique contributor(s) across all repositories" >&2

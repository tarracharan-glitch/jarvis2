#!/bin/bash
# Sync PR Finder - Find open PRs with pattern sync/production-to-main-*

set -e

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/lib/utils.sh"

# Check required commands
check_required_commands gh jq || exit 1

# Check GitHub authentication
check_gh_auth || exit 1

log_info "Searching for sync-production PRs..." >&2

# Read repositories from config (compatible with bash 3.x)
repo_urls=()
while IFS= read -r line; do
    repo_urls+=("$line")
done < <(read_repositories)

if [ ${#repo_urls[@]} -eq 0 ]; then
    log_error "No repositories found in configuration" >&2
    exit 1
fi

# Initialize JSON array
sync_prs_json="[]"

# Search for sync PRs in each repository
for repo_url in "${repo_urls[@]}"; do
    repo_full=$(parse_github_url "$repo_url")
    repo_name=$(get_repo_name "$repo_url")

    if [ -z "$repo_full" ]; then
        log_warning "Could not parse repository URL: $repo_url" >&2
        continue
    fi

    log_info "Checking $repo_name for sync PRs..." >&2

    # Search for PRs with head branch matching sync/production-to-main*
    prs=$(gh pr list \
        --repo "$repo_full" \
        --state open \
        --json number,url,title,headRefName,createdAt \
        --jq '[.[] | select(.headRefName | startswith("sync/production-to-main"))]' 2>&1)

    if [ $? -ne 0 ]; then
        log_warning "$repo_name: Failed to list PRs - $prs" >&2
        continue
    fi

    # Count PRs found
    pr_count=$(echo "$prs" | jq 'length')

    if [ "$pr_count" -gt 0 ]; then
        log_success "$repo_name: Found $pr_count sync PR(s)" >&2

        # Add repo info to each PR
        prs=$(echo "$prs" | jq --arg repo_name "$repo_name" --arg repo_full "$repo_full" '
            map(. + {
                repo_name: $repo_name,
                repo_full: $repo_full
            })
        ')

        # Merge into sync_prs_json
        sync_prs_json=$(echo "$sync_prs_json" | jq --argjson new_prs "$prs" '. + $new_prs')
    else
        log_info "$repo_name: No sync PRs found" >&2
    fi
done

# Count total sync PRs
total_sync_prs=$(echo "$sync_prs_json" | jq 'length')

# Build final output
output=$(jq -n \
    --argjson prs "$sync_prs_json" \
    --arg search_date "$(get_current_date)" \
    --arg search_time "$(date +"%H:%M:%S")" \
    --argjson total "$total_sync_prs" \
    '{
        search_date: $search_date,
        search_time: $search_time,
        total_sync_prs: $total,
        sync_prs: $prs
    }')

# Validate JSON
if ! validate_json "$output"; then
    log_error "Generated invalid JSON output" >&2
    exit 1
fi

# Write to output file
output_file=$(write_output "sync-prs-$(date +"%Y%m%d-%H%M%S").json" "$output" 2>&2)

# Output results: file path for tracking, JSON for piping
echo "$output_file"
echo "$output"

if [ "$total_sync_prs" -gt 0 ]; then
    log_warning "Found $total_sync_prs sync PR(s) that need to be merged before creating release PRs" >&2
else
    log_success "No pending sync PRs found - ready to create release PRs" >&2
fi

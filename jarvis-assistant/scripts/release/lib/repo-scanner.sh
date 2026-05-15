#!/bin/bash
# Repository Scanner - Scan repos for main vs production diff using GitHub API

set -e

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/lib/utils.sh"

# Check required commands
check_required_commands gh jq || exit 1

# Check GitHub authentication
check_gh_auth || exit 1

log_info "Scanning repositories for changes between main and production..." >&2

# Read repositories from config (compatible with bash 3.x)
repo_urls=()
while IFS= read -r line; do
    repo_urls+=("$line")
done < <(read_repositories)

if [ ${#repo_urls[@]} -eq 0 ]; then
    log_error "No repositories found in configuration" >&2
    exit 1
fi

log_info "Found ${#repo_urls[@]} repositories to scan" >&2

# Initialize JSON array
repos_json="[]"

# Scan each repository
for repo_url in "${repo_urls[@]}"; do
    repo_full=$(parse_github_url "$repo_url")
    repo_name=$(get_repo_name "$repo_url")

    if [ -z "$repo_full" ]; then
        log_warning "Could not parse repository URL: $repo_url" >&2
        continue
    fi

    log_info "Scanning $repo_name ($repo_full)..." >&2

    # Check if both branches exist
    main_exists=$(gh api "repos/$repo_full/git/ref/heads/main" --silent 2>&1 && echo "true" || echo "false")
    prod_exists=$(gh api "repos/$repo_full/git/ref/heads/production" --silent 2>&1 && echo "true" || echo "false")

    if [ "$main_exists" != "true" ]; then
        log_warning "$repo_name: main branch not found, skipping" >&2
        continue
    fi

    if [ "$prod_exists" != "true" ]; then
        log_warning "$repo_name: production branch not found, skipping" >&2
        continue
    fi

    # Compare branches using GitHub API
    comparison=$(gh api "repos/$repo_full/compare/production...main" 2>&1)

    if [ $? -ne 0 ]; then
        log_error "$repo_name: Failed to compare branches" >&2
        log_error "$comparison" >&2
        continue
    fi

    # Parse comparison results
    ahead_by=$(echo "$comparison" | jq -r '.ahead_by')
    behind_by=$(echo "$comparison" | jq -r '.behind_by')
    status=$(echo "$comparison" | jq -r '.status')

    # Extract commits
    commits=$(echo "$comparison" | jq -c '[.commits[] | {
        sha: .sha[0:7],
        author: .commit.author.name,
        message: .commit.message | split("\n")[0],
        date: .commit.author.date
    }]')

    # Build repo JSON
    repo_json=$(jq -n \
        --arg name "$repo_name" \
        --arg org "$(echo "$repo_full" | cut -d/ -f1)" \
        --arg repo "$(echo "$repo_full" | cut -d/ -f2)" \
        --arg url "$repo_url" \
        --argjson ahead "$ahead_by" \
        --argjson behind "$behind_by" \
        --arg status "$status" \
        --argjson commits "$commits" \
        '{
            name: $name,
            org: $org,
            repo: $repo,
            url: $url,
            has_changes: ($ahead > 0),
            commits_ahead: $ahead,
            commits_behind: $behind,
            status: $status,
            commits: $commits
        }')

    # Add to repos array
    repos_json=$(echo "$repos_json" | jq --argjson repo "$repo_json" '. += [$repo]')

    if [ "$ahead_by" -gt 0 ]; then
        log_success "$repo_name: $ahead_by commits ahead of production" >&2
    else
        log_info "$repo_name: No changes (up to date with production)" >&2
    fi
done

# Build final output
output=$(jq -n \
    --argjson repos "$repos_json" \
    --arg scan_date "$(get_current_date)" \
    --arg scan_time "$(date +"%H:%M:%S")" \
    '{
        scan_date: $scan_date,
        scan_time: $scan_time,
        repositories: $repos,
        total_repos: ($repos | length),
        repos_with_changes: ($repos | map(select(.has_changes)) | length)
    }')

# Validate JSON
if ! validate_json "$output"; then
    log_error "Generated invalid JSON output" >&2
    exit 1
fi

# Write to output file
output_file=$(write_output "repo-scan-$(date +"%Y%m%d-%H%M%S").json" "$output" 2>&2)

# Output results: file path for tracking, JSON for piping
echo "$output_file"
echo "$output"

log_success "Repository scan complete!" >&2
log_info "Found $(echo "$output" | jq -r '.repos_with_changes') repositories with changes" >&2

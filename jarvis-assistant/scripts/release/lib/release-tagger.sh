#!/bin/bash
# Release Tagger - Create full release tags after PRs are merged
# Run this after all release PRs have been merged to production

set -e

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/lib/utils.sh"

# Check required commands
check_required_commands gh jq || exit 1

# Check GitHub authentication
check_gh_auth || exit 1

# Parse arguments
TAG_NAME="${1:-}"
RELEASE_PRS_FILE="$2"

if [ -z "$TAG_NAME" ]; then
    log_error "Tag name is required"
    log_info "Usage: $0 <tag_name> [release_prs_file]"
    log_info "Example: $0 stable-prod-28-dec-2025"
    exit 1
fi

log_info "Creating release tags: $TAG_NAME"

# ============================================================================
# STEP 1: Get release PRs and check merge status
# ============================================================================

# If release PRs file provided, read from it
if [ -n "$RELEASE_PRS_FILE" ] && [ -f "$RELEASE_PRS_FILE" ]; then
    log_info "Reading release PRs from: $RELEASE_PRS_FILE"
    prs_data=$(cat "$RELEASE_PRS_FILE")
    release_prs=$(echo "$prs_data" | jq -c '.release_prs[] | select(.success)')
else
    # Try to find the most recent release-prs file in output directory
    latest_prs_file=$(ls -t "$OUTPUT_DIR"/release-prs-*.json 2>/dev/null | head -n 1)

    if [ -n "$latest_prs_file" ]; then
        log_info "Using latest release PRs file: $latest_prs_file"
        prs_data=$(cat "$latest_prs_file")
        release_prs=$(echo "$prs_data" | jq -c '.release_prs[] | select(.success)')
    else
        log_error "No release PRs file found. Please provide the file path."
        log_info "Usage: $0 <tag_name> <release_prs_file>"
        exit 1
    fi
fi

if [ -z "$release_prs" ]; then
    log_warning "No release PRs found to check"
    echo '{"releases": [], "total": 0, "all_merged": false}'
    exit 0
fi

pr_count=$(echo "$release_prs" | wc -l)
log_info "Checking merge status for $pr_count PR(s)..."

# ============================================================================
# STEP 2: Verify ALL PRs are merged before proceeding
# ============================================================================

unmerged_prs="[]"
merged_prs="[]"

while IFS= read -r pr_data; do
    [ -z "$pr_data" ] && continue

    repo_name=$(echo "$pr_data" | jq -r '.repo_name')
    repo_full=$(echo "$pr_data" | jq -r '.repo_full')
    pr_number=$(echo "$pr_data" | jq -r '.pr_number')
    pr_url=$(echo "$pr_data" | jq -r '.pr_url')

    # Fallback: extract pr_number from pr_url if empty (macOS compatibility fix)
    if [ -z "$pr_number" ] || [ "$pr_number" = "null" ]; then
        pr_number=$(echo "$pr_url" | sed 's|.*/pull/||')
    fi

    # Check PR state
    pr_state=$(gh pr view "$pr_number" --repo "$repo_full" --json state --jq '.state' 2>&1)

    if [ $? -ne 0 ]; then
        log_error "$repo_name: Failed to check PR status - $pr_state"
        unmerged_prs=$(echo "$unmerged_prs" | jq --arg repo "$repo_name" --arg url "$pr_url" --arg error "Failed to check status" \
            '. += [{repo_name: $repo, pr_url: $url, error: $error}]')
        continue
    fi

    if [ "$pr_state" = "MERGED" ]; then
        log_success "$repo_name: PR #$pr_number is merged ✓"
        merged_prs=$(echo "$merged_prs" | jq --argjson pr "$pr_data" '. += [$pr]')
    else
        log_warning "$repo_name: PR #$pr_number is NOT merged (state: $pr_state)"
        unmerged_prs=$(echo "$unmerged_prs" | jq --arg repo "$repo_name" --arg url "$pr_url" --arg state "$pr_state" \
            '. += [{repo_name: $repo, pr_url: $url, state: $state}]')
    fi

done <<< "$release_prs"

# Check if all PRs are merged
unmerged_count=$(echo "$unmerged_prs" | jq 'length')
merged_count=$(echo "$merged_prs" | jq 'length')

if [ "$unmerged_count" -gt 0 ]; then
    log_error ""
    log_error "=========================================="
    log_error "CANNOT CREATE TAGS - $unmerged_count PR(s) NOT MERGED"
    log_error "=========================================="
    log_error ""
    log_error "The following PRs must be merged before creating release tags:"
    echo "$unmerged_prs" | jq -r '.[] | "  - \(.repo_name): \(.pr_url) (\(.state // .error))"' >&2
    log_error ""
    log_info "Merge these PRs and run this command again."

    # Output status JSON
    output=$(jq -n \
        --argjson unmerged "$unmerged_prs" \
        --argjson merged_count "$merged_count" \
        --argjson unmerged_count "$unmerged_count" \
        '{
            all_merged: false,
            merged_count: $merged_count,
            unmerged_count: $unmerged_count,
            unmerged_prs: $unmerged,
            releases: []
        }')

    echo "$output"
    exit 1
fi

log_success "All $merged_count PR(s) are merged! Proceeding with tag creation..."

# ============================================================================
# STEP 3: Create full release tags
# ============================================================================

releases_json="[]"

# Convert merged_prs array to line-delimited JSON objects for iteration
merged_prs_lines=$(echo "$merged_prs" | jq -c '.[]')

while IFS= read -r pr_data; do
    [ -z "$pr_data" ] && continue

    repo_name=$(echo "$pr_data" | jq -r '.repo_name')
    repo_full=$(echo "$pr_data" | jq -r '.repo_full')

    log_info "Creating release for $repo_name..."

    # Release title
    release_title="Production Release $(date +"%d %B %Y")"

    # Create full release (not pre-release) using gh CLI with auto-generated notes
    release_result=$(gh release create "$TAG_NAME" \
        --repo "$repo_full" \
        --target production \
        --title "$release_title" \
        --generate-notes \
        --latest \
        2>&1)

    if [ $? -ne 0 ]; then
        log_error "$repo_name: Failed to create release - $release_result"

        # Check if tag already exists
        if echo "$release_result" | grep -q "already exists"; then
            log_warning "$repo_name: Tag $TAG_NAME already exists"

            # Get existing release URL
            existing_url=$(gh release view "$TAG_NAME" --repo "$repo_full" --json url --jq '.url' 2>/dev/null || echo "")

            if [ -n "$existing_url" ]; then
                log_info "$repo_name: Using existing release - $existing_url"

                release_json=$(jq -n \
                    --arg repo_name "$repo_name" \
                    --arg repo_full "$repo_full" \
                    --arg tag "$TAG_NAME" \
                    --arg url "$existing_url" \
                    '{
                        repo_name: $repo_name,
                        repo_full: $repo_full,
                        tag: $tag,
                        url: $url,
                        success: true,
                        already_existed: true
                    }')

                releases_json=$(echo "$releases_json" | jq --argjson release "$release_json" '. += [$release]')
                continue
            fi
        fi

        # Add failed release to results
        failed_release=$(jq -n \
            --arg repo_name "$repo_name" \
            --arg repo_full "$repo_full" \
            --arg tag "$TAG_NAME" \
            --arg error "$release_result" \
            '{
                repo_name: $repo_name,
                repo_full: $repo_full,
                tag: $tag,
                success: false,
                error: $error
            }')

        releases_json=$(echo "$releases_json" | jq --argjson release "$failed_release" '. += [$release]')
        continue
    fi

    # Extract release URL from output (macOS compatible)
    release_url=$(echo "$release_result" | grep -oE 'https://github.com[^[:space:]]+' | head -n 1)
    [ -z "$release_url" ] && release_url="$release_result"

    log_success "$repo_name: Release created - $release_url"

    # Build release JSON
    release_json=$(jq -n \
        --arg repo_name "$repo_name" \
        --arg repo_full "$repo_full" \
        --arg tag "$TAG_NAME" \
        --arg url "$release_url" \
        '{
            repo_name: $repo_name,
            repo_full: $repo_full,
            tag: $tag,
            url: $url,
            success: true,
            already_existed: false
        }')

    # Add to releases array
    releases_json=$(echo "$releases_json" | jq --argjson release "$release_json" '. += [$release]')

done <<< "$merged_prs_lines"

# ============================================================================
# STEP 4: Output results
# ============================================================================

total=$(echo "$releases_json" | jq 'length')
successful=$(echo "$releases_json" | jq '[.[] | select(.success)] | length')
failed=$((total - successful))

output=$(jq -n \
    --argjson releases "$releases_json" \
    --arg tag_name "$TAG_NAME" \
    --arg created_at "$(date -Iseconds 2>/dev/null || date +"%Y-%m-%dT%H:%M:%S%z")" \
    --argjson total "$total" \
    --argjson successful "$successful" \
    --argjson failed "$failed" \
    --argjson merged_count "$merged_count" \
    '{
        all_merged: true,
        merged_count: $merged_count,
        tag_name: $tag_name,
        created_at: $created_at,
        total_releases: $total,
        successful_releases: $successful,
        failed_releases: $failed,
        releases: $releases
    }')

# Validate JSON
if ! validate_json "$output"; then
    log_error "Generated invalid JSON output"
    exit 1
fi

# Write to output file
output_file=$(write_output "releases-$(date +"%Y%m%d-%H%M%S").json" "$output" 2>&2)

# Output results
echo "$output_file"
echo "$output"

if [ "$failed" -gt 0 ]; then
    log_error "$failed release(s) failed to create"
    exit 1
else
    log_success ""
    log_success "=========================================="
    log_success "RELEASE TAGS CREATED SUCCESSFULLY"
    log_success "=========================================="
    log_success "Tag: $TAG_NAME"
    log_success "Repositories: $successful"
    log_success ""
fi

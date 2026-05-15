#!/bin/bash
# Release Publisher - Publish pre-releases as latest releases

set -e

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/lib/utils.sh"

# Check required commands
check_required_commands gh jq || exit 1

# Check GitHub authentication
check_gh_auth || exit 1

# Parse arguments
TAG_NAME="${1:-stable-prod-$(get_tag_date)}"
RELEASES_FILE="$2"

log_info "Publishing releases for tag: $TAG_NAME" >&2

# If releases file provided, read from it
if [ -n "$RELEASES_FILE" ] && [ -f "$RELEASES_FILE" ]; then
    log_info "Reading releases from: $RELEASES_FILE" >&2
    releases_data=$(cat "$RELEASES_FILE")
    repos_to_publish=$(echo "$releases_data" | jq -c '.releases[] | select(.success)')
else
    log_error "No releases file provided. Please provide the releases JSON file." >&2
    exit 1
fi

if [ -z "$repos_to_publish" ]; then
    log_warning "No releases found to publish" >&2
    echo '{"published_releases": [], "total_published": 0}'
    exit 0
fi

count=$(echo "$repos_to_publish" | wc -l)
log_info "Will publish $count release(s)" >&2

# Initialize JSON array for published releases
published_json="[]"

# Publish each release
while IFS= read -r release_data; do
    repo_name=$(echo "$release_data" | jq -r '.repo_name')
    repo_full=$(echo "$release_data" | jq -r '.repo_full')
    release_url=$(echo "$release_data" | jq -r '.url')

    log_info "Publishing release for $repo_name..." >&2

    # Edit release to remove prerelease flag and set as latest
    publish_result=$(gh release edit "$TAG_NAME" \
        --repo "$repo_full" \
        --prerelease=false \
        --latest \
        2>&1)

    if [ $? -ne 0 ]; then
        log_error "$repo_name: Failed to publish release - $publish_result" >&2

        # Add failed publish to results
        failed_publish=$(jq -n \
            --arg repo_name "$repo_name" \
            --arg repo_full "$repo_full" \
            --arg tag "$TAG_NAME" \
            --arg url "$release_url" \
            --arg error "$publish_result" \
            '{
                repo_name: $repo_name,
                repo_full: $repo_full,
                tag: $tag,
                url: $url,
                success: false,
                error: $error
            }')

        published_json=$(echo "$published_json" | jq --argjson publish "$failed_publish" '. += [$publish]')
        continue
    fi

    log_success "$repo_name: Release published - $release_url" >&2

    # Build published release JSON
    publish_json=$(jq -n \
        --arg repo_name "$repo_name" \
        --arg repo_full "$repo_full" \
        --arg tag "$TAG_NAME" \
        --arg url "$release_url" \
        '{
            repo_name: $repo_name,
            repo_full: $repo_full,
            tag: $tag,
            url: $url,
            success: true
        }')

    # Add to published array
    published_json=$(echo "$published_json" | jq --argjson publish "$publish_json" '. += [$publish]')

done <<< "$repos_to_publish"

# Count successful publishes
total_published=$(echo "$published_json" | jq 'length')
successful_published=$(echo "$published_json" | jq '[.[] | select(.success)] | length')
failed_published=$((total_published - successful_published))

# Build final output
output=$(jq -n \
    --argjson publishes "$published_json" \
    --arg tag_name "$TAG_NAME" \
    --arg published_at "$(date --iso-8601=seconds)" \
    --argjson total "$total_published" \
    --argjson successful "$successful_published" \
    --argjson failed "$failed_published" \
    '{
        tag_name: $tag_name,
        published_at: $published_at,
        total_published: $total,
        successful_published: $successful,
        failed_published: $failed,
        published_releases: $publishes
    }')

# Validate JSON
if ! validate_json "$output"; then
    log_error "Generated invalid JSON output" >&2
    exit 1
fi

# Write to output file
output_file=$(write_output "published-releases-$(date +"%Y%m%d-%H%M%S").json" "$output" 2>&2)

# Output results: file path for tracking, JSON for piping
echo "$output_file"
echo "$output"

if [ "$failed_published" -gt 0 ]; then
    log_error "$failed_published release(s) failed to publish" >&2
    exit 1
else
    log_success "Successfully published $successful_published release(s)" >&2
fi

#!/bin/bash
# Weekly Release Initialization Script
# Generates weekly-release.md with pre-populated repository analysis

set -e

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/utils.sh"

# Check required commands
check_required_commands gh jq sed || exit 1

# Check GitHub authentication
check_gh_auth || exit 1

# Check Slack token is available
check_slack_token || exit 1

echo "============================================"
echo "   Weekly Release Initialization"
echo "============================================"
echo ""

# Step 1: Parse Release Captains from argument or prompt
log_info "Step 1: Release Captains"
echo ""

# Check if captains were passed as argument (comma-separated)
if [ -n "$1" ]; then
    # Captains provided as argument - parse comma-separated list
    IFS=',' read -ra captain_names <<< "$1"
    selected_captains_json="["
    first=true
    for captain in "${captain_names[@]}"; do
        # Trim whitespace
        captain=$(echo "$captain" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
        if [ -n "$captain" ]; then
            if [ "$first" = true ]; then
                selected_captains_json="$selected_captains_json\"$captain\""
                first=false
            else
                selected_captains_json="$selected_captains_json, \"$captain\""
            fi
        fi
    done
    selected_captains_json="$selected_captains_json]"

    # Validate at least one captain
    captain_count=$(echo "$selected_captains_json" | jq 'length')
    if [ "$captain_count" -eq 0 ]; then
        log_error "No valid release captains provided"
        exit 1
    fi

    selected_captains_list=$(echo "$selected_captains_json" | jq -r 'join(", ")')
    log_info "Using provided release captains: $selected_captains_list"
else
    # No argument - use interactive selection
    # Read available captains from config (compatible with bash 3.x)
    captains_list=$(read_user_mapping | jq -r '.release_captains[]')
    captains_array=()
    while IFS= read -r line; do
        [ -n "$line" ] && captains_array+=("$line")
    done <<< "$captains_list"

    if [ ${#captains_array[@]} -eq 0 ]; then
        log_error "No release captains found in user-mapping.json"
        exit 1
    fi

    # Display captains and prompt for selection
    selected_captains_json=$(select_from_list "Available Release Captains:" "${captains_array[@]}")
    selected_captains_array=$(echo "$selected_captains_json" | jq -r '.[]')

    if [ -z "$selected_captains_array" ]; then
        log_error "No release captains selected"
        exit 1
    fi

    # Convert to comma-separated list
    selected_captains_list=$(echo "$selected_captains_json" | jq -r 'join(", ")')
fi

log_success "Selected Release Captains: $selected_captains_list"
echo ""

# Step 2: Calculate Release Date Information
log_info "Step 2: Calculate Release Date Information"

RELEASE_DATE=$(get_current_date)
RELEASE_DATE_FORMATTED=$(get_formatted_date)
RELEASE_DAY=$(get_day_of_week)
TAG_NAME="stable-prod-$(get_tag_date)"
RELEASE_DATE_DISPLAY="$(date +"%B %d, %Y")"
SCAN_TIMESTAMP=$(date +"%Y-%m-%d %H:%M:%S")

log_info "Release Date: $RELEASE_DATE"
log_info "Tag Name: $TAG_NAME"
echo ""

# Step 3: Scan Repositories
log_info "Step 3: Scanning Repositories for Changes"
echo ""

scan_output=$("$LIB_DIR/repo-scanner.sh")
scan_file=$(echo "$scan_output" | head -n 1)
scan_json=$(echo "$scan_output" | tail -n +2)

if [ ! -f "$scan_file" ]; then
    log_error "Repository scan failed - output file not found"
    exit 1
fi

# Parse scan results
repos_with_changes=$(echo "$scan_json" | jq -r '.repositories[] | select(.has_changes)')
repos_with_changes_count=$(echo "$scan_json" | jq -r '.repos_with_changes')
repos_with_changes_names=$(echo "$scan_json" | jq -r '[.repositories[] | select(.has_changes) | .name] | join(", ")')

log_success "Found $repos_with_changes_count repositories with changes"
echo ""

# Step 3.5: Send Slack Notification
SLACK_THREAD_URL=""
SLACK_CHANNEL_ID=""
SLACK_THREAD_TS=""

if [ "$repos_with_changes_count" -gt 0 ]; then
    log_info "Step 3.5: Sending Release Notes to Slack"
    echo ""

    # Source slack notifier
    source "$LIB_DIR/slack-notifier.sh"

    # Send notification and capture output
    slack_output=$(send_release_notification "$scan_json" "$RELEASE_DATE_DISPLAY" "$TAG_NAME" 2>&1)
    slack_result=$?

    if [ $slack_result -eq 0 ]; then
        log_success "Release notes sent to Slack!"

        # Extract thread info from output (format: THREAD_INFO:channel:ts:url)
        thread_info_line=$(echo "$slack_output" | grep "^THREAD_INFO:" | tail -n 1)
        if [ -n "$thread_info_line" ]; then
            SLACK_CHANNEL_ID=$(echo "$thread_info_line" | cut -d: -f2)
            SLACK_THREAD_TS=$(echo "$thread_info_line" | cut -d: -f3)
            SLACK_THREAD_URL=$(echo "$thread_info_line" | cut -d: -f4-)
            log_info "Slack thread URL: $SLACK_THREAD_URL"
        fi
    else
        log_warning "Failed to send Slack notification (continuing anyway)"
        echo "$slack_output"
    fi
    echo ""
else
    log_info "Skipping Slack notification - no repositories with changes"
    echo ""
fi

# Generate repository scan table
repo_scan_table="| Repository | Status | Commits Ahead |\n|------------|--------|---------------|"

while IFS= read -r repo; do
    if [ -z "$repo" ]; then
        continue
    fi

    name=$(echo "$repo" | jq -r '.name')
    commits_ahead=$(echo "$repo" | jq -r '.commits_ahead')

    repo_scan_table="$repo_scan_table\n| $name | ✅ Has changes | $commits_ahead commits |"
done <<< "$(echo "$scan_json" | jq -c '.repositories[] | select(.has_changes)')"

# Add repos without changes
while IFS= read -r repo; do
    if [ -z "$repo" ]; then
        continue
    fi

    name=$(echo "$repo" | jq -r '.name')

    repo_scan_table="$repo_scan_table\n| $name | ⚪ No changes | 0 commits |"
done <<< "$(echo "$scan_json" | jq -c '.repositories[] | select(.has_changes | not)')"

# Step 4: Find Sync PRs
log_info "Step 4: Finding Sync-Production PRs"
echo ""

sync_pr_output=$("$LIB_DIR/sync-pr-finder.sh")
sync_pr_file=$(echo "$sync_pr_output" | head -n 1)
sync_pr_json=$(echo "$sync_pr_output" | tail -n +2)

if [ ! -f "$sync_pr_file" ]; then
    log_error "Sync PR finder failed - output file not found"
    exit 1
fi

total_sync_prs=$(echo "$sync_pr_json" | jq -r '.total_sync_prs')
sync_pr_timestamp=$(date +"%Y-%m-%d %H:%M:%S")

log_success "Found $total_sync_prs sync PR(s)"
echo ""

# Generate sync PR section
if [ "$total_sync_prs" -gt 0 ]; then
    sync_pr_section="**Results**:\n| Repository | PR Number | PR URL | Branch |\n|------------|-----------|--------|--------|"

    while IFS= read -r pr; do
        if [ -z "$pr" ]; then
            continue
        fi

        repo_name=$(echo "$pr" | jq -r '.repo_name')
        pr_number=$(echo "$pr" | jq -r '.number')
        pr_url=$(echo "$pr" | jq -r '.url')
        branch=$(echo "$pr" | jq -r '.headRefName')

        sync_pr_section="$sync_pr_section\n| $repo_name | #$pr_number | $pr_url | $branch |"
    done <<< "$(echo "$sync_pr_json" | jq -c '.sync_prs[]')"

    # Phase 2 content - manual action required
    phase2_content="### Task 2.1: User Action Required

**Please merge the following PRs before continuing**:

"

    while IFS= read -r pr; do
        if [ -z "$pr" ]; then
            continue
        fi

        repo_name=$(echo "$pr" | jq -r '.repo_name')
        pr_url=$(echo "$pr" | jq -r '.url')

        phase2_content="$phase2_content- [ ] **$repo_name**: [$pr_url]($pr_url)\n"
    done <<< "$(echo "$sync_pr_json" | jq -c '.sync_prs[]')"

    phase2_content="$phase2_content
**After merging all sync PRs, tell Claude**: \`\"Continue with weekly-release.md\"\`"
else
    sync_pr_section="**Results**: ✅ No sync PRs found - ready to proceed with release"
    phase2_content="### ✅ No Manual Action Required

No sync PRs found. Proceeding directly to Phase 3."
fi

# Step 5: Generate weekly-release.md
log_info "Step 5: Generating weekly-release.md"
echo ""

# Read template
template_file="$TEMPLATE_DIR/weekly-release-template.md"

if [ ! -f "$template_file" ]; then
    log_error "Template file not found: $template_file"
    exit 1
fi

# Copy template
output_file="$SCRIPT_DIR/weekly-release.md"
cp "$template_file" "$output_file"

# Replace placeholders (use sed -i '' for macOS compatibility)
sed -i '' "s|{{RELEASE_DATE}}|$RELEASE_DATE|g" "$output_file"
sed -i '' "s|{{RELEASE_DATE_FORMATTED}}|$RELEASE_DATE_FORMATTED|g" "$output_file"
sed -i '' "s|{{RELEASE_DAY}}|$RELEASE_DAY|g" "$output_file"
sed -i '' "s|{{TAG_NAME}}|$TAG_NAME|g" "$output_file"
sed -i '' "s|{{RELEASE_DATE_DISPLAY}}|$RELEASE_DATE_DISPLAY|g" "$output_file"
sed -i '' "s|{{RELEASE_CAPTAINS_LIST}}|$selected_captains_list|g" "$output_file"
sed -i '' "s|{{SCAN_TIMESTAMP}}|$SCAN_TIMESTAMP|g" "$output_file"
sed -i '' "s|{{SYNC_PR_TIMESTAMP}}|$sync_pr_timestamp|g" "$output_file"
sed -i '' "s|{{REPOS_TO_RELEASE_COUNT}}|$repos_with_changes_count|g" "$output_file"
sed -i '' "s|{{REPOS_TO_RELEASE_LIST}}|$repos_with_changes_names|g" "$output_file"

# Replace JSON placeholder
escaped_json=$(echo "$selected_captains_json" | sed 's/"/\\"/g' | tr -d '\n')
sed -i '' "s|{{RELEASE_CAPTAINS_JSON}}|$escaped_json|g" "$output_file"

# Replace multiline content
# Note: Using perl for multiline replacement (more reliable than sed)
perl -i -pe "s|{{REPO_SCAN_TABLE}}|$(echo -e "$repo_scan_table" | sed 's/|/\\|/g')|g" "$output_file"
perl -i -pe "s|{{SYNC_PR_SECTION}}|$(echo -e "$sync_pr_section" | sed 's/|/\\|/g')|g" "$output_file"
perl -i -pe "s|{{PHASE2_CONTENT}}|$(echo -e "$phase2_content" | sed 's/|/\\|/g')|g" "$output_file"

# Replace Slack thread info placeholders
sed -i '' "s|{{SLACK_THREAD_URL}}|$SLACK_THREAD_URL|g" "$output_file"
sed -i '' "s|{{SLACK_CHANNEL_ID}}|$SLACK_CHANNEL_ID|g" "$output_file"
sed -i '' "s|{{SLACK_THREAD_TS}}|$SLACK_THREAD_TS|g" "$output_file"

# Initialize contributor tables placeholder
sed -i '' "s|{{CONTRIBUTOR_TABLES}}|<!-- Will be populated by Claude in Phase 5 -->|g" "$output_file"

log_success "Generated: $output_file"
echo ""

# Step 6: Summary
echo "============================================"
echo "   Release Initialization Complete!"
echo "============================================"
echo ""
echo "📋 Release Summary:"
echo "   Release Date: $RELEASE_DATE_DISPLAY"
echo "   Release Captains: $selected_captains_list"
echo "   Tag Name: $TAG_NAME"
echo "   Repositories with Changes: $repos_with_changes_count"
echo "   Sync PRs Found: $total_sync_prs"
echo ""
echo "📄 Generated File: $output_file"
echo ""

if [ "$total_sync_prs" -gt 0 ]; then
    log_warning "⚠️  Manual Action Required: Merge $total_sync_prs sync PR(s) before proceeding"
    echo ""
fi

echo "🤖 Next Steps:"
echo "   1. Review the generated weekly-release.md"
if [ "$total_sync_prs" -gt 0 ]; then
    echo "   2. Merge the sync PRs listed in the file"
    echo "   3. Tell Claude: 'Execute weekly-release.md'"
else
    echo "   2. Tell Claude: 'Execute weekly-release.md'"
fi
echo ""
echo "✨ Claude will orchestrate the rest of the release process!"

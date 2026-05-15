#!/bin/bash
# Slack Notifier - Post release notes to Slack with commit details organized by developer
# Uses Python Slack CLI for threading support

set -e

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/lib/utils.sh"

# Check required commands
check_required_commands python3 jq || exit 1

# Python slack script location
SLACK_CLI="$LIB_DIR/slack.py"

# Read Slack configuration
read_slack_config() {
    local config_file="$CONFIG_DIR/slack-config.json"

    if [ ! -f "$config_file" ]; then
        log_error "Slack config file not found: $config_file"
        return 1
    fi

    cat "$config_file"
}

# Get Slack user ID for a git author name
get_slack_id_for_author() {
    local author_name="$1"
    local mapping=$(read_user_mapping)

    # Try exact match first
    local slack_id=$(echo "$mapping" | jq -r --arg name "$author_name" \
        '.users[] | select(.name == $name) | .slack_id // empty')

    # If no exact match, try partial match (first name or last name)
    if [ -z "$slack_id" ]; then
        slack_id=$(echo "$mapping" | jq -r --arg name "$author_name" \
            '.users[] | select(.name | ascii_downcase | contains($name | ascii_downcase)) | .slack_id // empty' | head -n 1)
    fi

    # If still no match, try matching by github username patterns
    if [ -z "$slack_id" ]; then
        slack_id=$(echo "$mapping" | jq -r --arg name "$author_name" \
            '.users[] | select(.github_username | ascii_downcase | contains($name | ascii_downcase | split(" ")[0])) | .slack_id // empty' | head -n 1)
    fi

    echo "$slack_id"
}

# Format author with Slack mention if available
format_author() {
    local author_name="$1"
    local slack_id=$(get_slack_id_for_author "$author_name")

    if [ -n "$slack_id" ] && [ "$slack_id" != "null" ] && [ "$slack_id" != "" ]; then
        echo "<@$slack_id>"
    else
        echo "$author_name"
    fi
}

# Post message using Python Slack CLI
post_message() {
    local channel_id="$1"
    local message="$2"
    local bot_token="$3"

    SLACK_BOT_TOKEN="$bot_token" python3 "$SLACK_CLI" post \
        --channel "$channel_id" \
        --message "$message"
}

# Reply to thread using Python Slack CLI
reply_to_thread() {
    local channel_id="$1"
    local thread_ts="$2"
    local message="$3"
    local bot_token="$4"

    SLACK_BOT_TOKEN="$bot_token" python3 "$SLACK_CLI" reply \
        --channel "$channel_id" \
        --thread-ts "$thread_ts" \
        --message "$message"
}

# Build main message (posted to channel)
build_main_message() {
    local release_date="$1"
    local tag_name="$2"
    local repos_summary="$3"
    local dev_count="$4"

    cat <<EOF
:rocket: *Weekly Release - Release Notes*

:calendar: *Scheduled:* ${release_date}  |  :label: *Tag:* \`${tag_name}\`

The following changes are going to production.
*Please confirm these have been tested on QA.*

${repos_summary}

:busts_in_silhouette: *${dev_count} contributors* - see thread for your commits

:white_check_mark: React with :white_check_mark: to confirm your changes are QA-tested
:x: Reply in thread if any changes should *NOT* go to production
EOF
}

# Build developer message (posted to thread)
# Groups commits by repo for a single developer
build_dev_message() {
    local author_name="$1"
    local dev_commits_json="$2"

    local formatted_author=$(format_author "$author_name")
    local total_commits=$(echo "$dev_commits_json" | jq 'length')

    local header=":bust_in_silhouette: ${formatted_author} (${total_commits} commits)"
    local body=""

    # Group commits by repo
    local repos=$(echo "$dev_commits_json" | jq -r '[.[].repo] | unique | .[]')

    while IFS= read -r repo; do
        if [ -z "$repo" ]; then
            continue
        fi

        # Get commits for this repo
        local repo_commits=$(echo "$dev_commits_json" | jq -c --arg repo "$repo" '[.[] | select(.repo == $repo)]')
        local repo_count=$(echo "$repo_commits" | jq 'length')

        body="${body}

:package: *${repo}* (${repo_count})"

        # Add each commit
        while IFS= read -r commit; do
            if [ -z "$commit" ]; then
                continue
            fi

            local message=$(echo "$commit" | jq -r '.message' | head -c 60)
            local sha=$(echo "$commit" | jq -r '.sha')
            # Escape special characters for Slack
            message=$(echo "$message" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')
            # Build commit URL
            local commit_url="https://github.com/CBX1/${repo}/commit/${sha}"

            body="${body}
• <${commit_url}|\`${sha}\`> ${message}"
        done <<< "$(echo "$repo_commits" | jq -c '.[]')"

    done <<< "$repos"

    # Add visual divider at end for spacing between messages in thread
    echo "${header}${body}

━━━━━━━━━━━━━━━━━━━━"
}

# Transform scan JSON from repo-based to author-based structure
get_commits_by_author() {
    local scan_json="$1"

    # Extract all commits with repo info, group by author
    echo "$scan_json" | jq '
        [.repositories[] | select(.has_changes) |
            .name as $repo |
            .commits[] |
            {repo: $repo, author: .author, message: .message, sha: .sha, date: .date}
        ] | group_by(.author) |
        map({
            author: .[0].author,
            commits: .
        }) |
        sort_by(.author)
    '
}

# Main function - send release notification with threading (organized by developer)
send_release_notification() {
    local scan_json="$1"
    local release_date="$2"
    local tag_name="$3"

    if [ -z "$scan_json" ]; then
        log_error "No scan JSON provided"
        return 1
    fi

    # Read config (channel_id from config, token from environment)
    local slack_config=$(read_slack_config)
    local bot_token="$SLACK_BOT_TOKEN"
    local channel_id=$(echo "$slack_config" | jq -r '.channel_id')

    # Validate config
    if [ -z "$bot_token" ]; then
        log_error "SLACK_BOT_TOKEN environment variable is not set"
        return 1
    fi

    if [ -z "$channel_id" ] || [ "$channel_id" = "null" ] || [ "$channel_id" = "YOUR_CHANNEL_ID_HERE" ]; then
        log_error "Slack channel_id not configured in slack-config.json"
        return 1
    fi

    # Build repos summary for main message
    local repos_summary=""
    while IFS= read -r repo; do
        if [ -z "$repo" ]; then
            continue
        fi
        local name=$(echo "$repo" | jq -r '.name')
        local count=$(echo "$repo" | jq -r '.commits_ahead')
        repos_summary="${repos_summary}
• *${name}*: ${count} commits"
    done <<< "$(echo "$scan_json" | jq -c '.repositories[] | select(.has_changes)')"

    # Get commits grouped by author
    local commits_by_author=$(get_commits_by_author "$scan_json")
    local dev_count=$(echo "$commits_by_author" | jq 'length')

    # Build and send main message
    log_info "Posting main release message to Slack..."
    local main_message=$(build_main_message "$release_date" "$tag_name" "$repos_summary" "$dev_count")

    local post_result=$(post_message "$channel_id" "$main_message" "$bot_token")

    if [ $? -ne 0 ]; then
        log_error "Failed to post main message: $post_result"
        return 1
    fi

    # Extract thread_ts from response
    local thread_ts=$(echo "$post_result" | jq -r '.ts')

    if [ -z "$thread_ts" ] || [ "$thread_ts" = "null" ]; then
        log_error "Failed to get thread_ts from response: $post_result"
        return 1
    fi

    log_success "Main message posted (thread_ts: $thread_ts)"

    # Post each developer's commits as thread replies
    while IFS= read -r dev_data; do
        if [ -z "$dev_data" ]; then
            continue
        fi

        local author_name=$(echo "$dev_data" | jq -r '.author')
        local dev_commits=$(echo "$dev_data" | jq -c '.commits')
        local commit_count=$(echo "$dev_commits" | jq 'length')

        # Skip bots
        if [[ "$author_name" == *"[bot]"* ]]; then
            log_info "Skipping bot: $author_name"
            continue
        fi

        log_info "Posting commits for $author_name ($commit_count commits) to thread..."

        local dev_message=$(build_dev_message "$author_name" "$dev_commits")

        # Check message length - Slack has ~3000 char limit per block
        local msg_length=${#dev_message}
        if [ "$msg_length" -gt 2800 ]; then
            log_warning "$author_name has long message ($msg_length chars), may be truncated"
        fi

        local reply_result=$(reply_to_thread "$channel_id" "$thread_ts" "$dev_message" "$bot_token")

        if [ $? -ne 0 ]; then
            log_warning "Failed to post $author_name commits: $reply_result"
        else
            log_success "$author_name commits posted to thread"
        fi

        # Small delay to avoid rate limiting
        sleep 0.5
    done <<< "$(echo "$commits_by_author" | jq -c '.[]')"

    log_success "Release notification sent successfully!"

    # Build and output thread URL for caller to capture
    local workspace=$(echo "$slack_config" | jq -r '.workspace // "slack"')
    local thread_ts_url=$(echo "$thread_ts" | tr -d '.')
    local thread_url="https://${workspace}.slack.com/archives/${channel_id}/p${thread_ts_url}"

    # Output thread info as JSON on last line (caller can parse this)
    echo ""
    echo "THREAD_INFO:${channel_id}:${thread_ts}:${thread_url}"

    return 0
}

# If script is run directly (not sourced)
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    # Expect scan JSON file as argument
    if [ $# -lt 1 ]; then
        echo "Usage: $0 <scan-json-file> [release-date] [tag-name]"
        echo ""
        echo "Arguments:"
        echo "  scan-json-file  Path to repository scan JSON file"
        echo "  release-date    Release date (default: today)"
        echo "  tag-name        Git tag name (default: auto-generated)"
        exit 1
    fi

    scan_file="$1"
    release_date="${2:-$(date +"%B %d, %Y")}"
    tag_name="${3:-stable-prod-$(get_tag_date)}"

    if [ ! -f "$scan_file" ]; then
        log_error "Scan file not found: $scan_file"
        exit 1
    fi

    scan_json=$(cat "$scan_file")

    send_release_notification "$scan_json" "$release_date" "$tag_name"
fi

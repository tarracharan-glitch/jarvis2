#!/bin/bash
# Slack Approval Checker - Check reactions on release thread messages
# Verifies that all contributors have approved their commits with ✅ reaction

set -e

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$SCRIPT_DIR/lib/utils.sh"

# Check required commands
check_required_commands python3 jq || exit 1

# Check Slack token is available
check_slack_token || exit 1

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

# Get user name from Slack ID
get_name_for_slack_id() {
    local slack_id="$1"
    local mapping=$(read_user_mapping)

    local name=$(echo "$mapping" | jq -r --arg id "$slack_id" \
        '.users[] | select(.slack_id == $id) | .name // empty')

    if [ -z "$name" ]; then
        echo "$slack_id"
    else
        echo "$name"
    fi
}

# Check if a message has a specific reaction
has_reaction() {
    local message="$1"
    local reaction_name="$2"

    # Check reactions array for the specified reaction
    local has_it=$(echo "$message" | jq -r --arg reaction "$reaction_name" \
        '.reactions // [] | map(select(.name == $reaction)) | length > 0')

    [ "$has_it" = "true" ]
}

# Extract Slack user ID from message text (format: <@U12345678>)
extract_mentioned_user() {
    local text="$1"
    echo "$text" | grep -oE '<@[A-Z0-9]+>' | head -1 | tr -d '<@>'
}

# Parse Slack URL to get channel and thread_ts
parse_slack_url() {
    local url="$1"
    # SLACK_BOT_TOKEN should already be set in environment
    python3 "$SLACK_CLI" parse-url "$url"
}

# Get thread replies
get_thread_replies() {
    local channel_id="$1"
    local thread_ts="$2"
    # SLACK_BOT_TOKEN should already be set in environment
    python3 "$SLACK_CLI" thread \
        --channel "$channel_id" \
        --thread-ts "$thread_ts"
}

# Main function - check approvals in thread
check_approvals() {
    local channel_id="$1"
    local thread_ts="$2"

    if [ -z "$channel_id" ] || [ -z "$thread_ts" ]; then
        log_error "Missing channel_id or thread_ts"
        return 1
    fi

    log_info "Fetching thread replies from Slack..."

    # Get thread replies
    local thread_response=$(get_thread_replies "$channel_id" "$thread_ts")

    if [ $? -ne 0 ]; then
        log_error "Failed to get thread replies: $thread_response"
        return 1
    fi

    # Check if response is ok
    local is_ok=$(echo "$thread_response" | jq -r '.ok // false')
    if [ "$is_ok" != "true" ]; then
        log_error "Slack API error: $(echo "$thread_response" | jq -r '.error // "unknown"')"
        return 1
    fi

    # Get messages (skip first one - it's the parent message)
    local messages=$(echo "$thread_response" | jq -c '.messages[1:]')
    local message_count=$(echo "$messages" | jq 'length')

    log_info "Found $message_count contributor messages in thread"

    # Build approval status
    local approvals='{"contributors": [], "all_approved": true, "has_blockers": false, "checked_at": "'$(date -u +"%Y-%m-%dT%H:%M:%SZ")'"}'

    while IFS= read -r message; do
        if [ -z "$message" ]; then
            continue
        fi

        # Extract mentioned user from message text
        local text=$(echo "$message" | jq -r '.text // ""')
        local mentioned_user=$(extract_mentioned_user "$text")

        if [ -z "$mentioned_user" ]; then
            # No user mention found, skip
            continue
        fi

        # Get user name
        local user_name=$(get_name_for_slack_id "$mentioned_user")

        # Check for white_check_mark reaction (approval)
        local approved="false"
        if has_reaction "$message" "white_check_mark"; then
            approved="true"
        fi

        # Also check for checkmark variants
        if [ "$approved" = "false" ] && has_reaction "$message" "heavy_check_mark"; then
            approved="true"
        fi
        if [ "$approved" = "false" ] && has_reaction "$message" "ballot_box_with_check"; then
            approved="true"
        fi

        # Check for X reactions (blocker/objection)
        local blocked="false"
        if has_reaction "$message" "x"; then
            blocked="true"
        fi
        if [ "$blocked" = "false" ] && has_reaction "$message" "heavy_multiplication_x"; then
            blocked="true"
        fi
        if [ "$blocked" = "false" ] && has_reaction "$message" "negative_squared_cross_mark"; then
            blocked="true"
        fi
        if [ "$blocked" = "false" ] && has_reaction "$message" "no_entry"; then
            blocked="true"
        fi
        if [ "$blocked" = "false" ] && has_reaction "$message" "no_entry_sign"; then
            blocked="true"
        fi

        # Get message timestamp for reference
        local msg_ts=$(echo "$message" | jq -r '.ts // ""')

        # Add to approvals
        approvals=$(echo "$approvals" | jq \
            --arg name "$user_name" \
            --arg slack_id "$mentioned_user" \
            --arg approved "$approved" \
            --arg blocked "$blocked" \
            --arg msg_ts "$msg_ts" \
            '.contributors += [{
                "name": $name,
                "slack_id": $slack_id,
                "approved": ($approved == "true"),
                "blocked": ($blocked == "true"),
                "message_ts": $msg_ts
            }]')

        # Update all_approved flag
        if [ "$approved" = "false" ]; then
            approvals=$(echo "$approvals" | jq '.all_approved = false')
        fi

        # Update has_blockers flag
        if [ "$blocked" = "true" ]; then
            approvals=$(echo "$approvals" | jq '.has_blockers = true')
        fi

    done <<< "$(echo "$messages" | jq -c '.[]')"

    # Output results
    echo "$approvals"
}

# Print human-readable approval status
print_approval_status() {
    local approvals="$1"

    local all_approved=$(echo "$approvals" | jq -r '.all_approved')
    local has_blockers=$(echo "$approvals" | jq -r '.has_blockers')
    local checked_at=$(echo "$approvals" | jq -r '.checked_at')
    local total=$(echo "$approvals" | jq '.contributors | length')
    local approved_count=$(echo "$approvals" | jq '[.contributors[] | select(.approved)] | length')
    local blocked_count=$(echo "$approvals" | jq '[.contributors[] | select(.blocked)] | length')

    echo ""
    echo "============================================"
    echo "   Release Go-Ahead Status"
    echo "   Checked: $checked_at"
    echo "============================================"

    # Show blockers prominently at the top if any exist
    if [ "$has_blockers" = "true" ]; then
        echo ""
        echo "   🚨 BLOCKERS DETECTED ($blocked_count):"
        echo "   ────────────────────────────────────"
        while IFS= read -r contributor; do
            if [ -z "$contributor" ]; then
                continue
            fi
            local name=$(echo "$contributor" | jq -r '.name')
            local blocked=$(echo "$contributor" | jq -r '.blocked')
            if [ "$blocked" = "true" ]; then
                echo "   ❌ $name - BLOCKED (reacted with ❌)"
            fi
        done <<< "$(echo "$approvals" | jq -c '.contributors[]')"
        echo "   ────────────────────────────────────"
        echo ""
        echo "   ⛔ RELEASE CANNOT PROCEED until blockers are resolved!"
        echo ""
    fi

    echo ""
    # Print each contributor
    while IFS= read -r contributor; do
        if [ -z "$contributor" ]; then
            continue
        fi

        local name=$(echo "$contributor" | jq -r '.name')
        local approved=$(echo "$contributor" | jq -r '.approved')
        local blocked=$(echo "$contributor" | jq -r '.blocked')

        if [ "$blocked" = "true" ]; then
            echo "   ❌ $name - BLOCKED"
        elif [ "$approved" = "true" ]; then
            echo "   ✅ $name - Approved"
        else
            echo "   ⏳ $name - Pending"
        fi
    done <<< "$(echo "$approvals" | jq -c '.contributors[]')"

    echo ""
    echo "   Status: $approved_count/$total approved"
    if [ "$blocked_count" -gt 0 ]; then
        echo "   Blockers: $blocked_count"
    fi

    if [ "$has_blockers" = "true" ]; then
        echo ""
        echo "   🛑 RELEASE BLOCKED - Resolve issues with contributors who reacted ❌"
    elif [ "$all_approved" = "true" ]; then
        echo ""
        echo "   🎉 All contributors have approved!"
        echo "   Ready to proceed with release."
    else
        echo ""
        echo "   ⚠️  Waiting for remaining approvals."
        echo "   Ask pending contributors to react with ✅ on their message."
    fi
    echo ""
}

# Main entry point
main() {
    local channel_id=""
    local thread_ts=""
    local slack_url=""
    local output_format="human"

    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --channel|-c)
                channel_id="$2"
                shift 2
                ;;
            --thread-ts|-t)
                thread_ts="$2"
                shift 2
                ;;
            --url|-u)
                slack_url="$2"
                shift 2
                ;;
            --json|-j)
                output_format="json"
                shift
                ;;
            --help|-h)
                echo "Usage: $0 [OPTIONS]"
                echo ""
                echo "Options:"
                echo "  --channel, -c     Slack channel ID"
                echo "  --thread-ts, -t   Thread timestamp"
                echo "  --url, -u         Slack thread URL (alternative to channel + thread-ts)"
                echo "  --json, -j        Output as JSON only"
                echo "  --help, -h        Show this help"
                echo ""
                echo "If no arguments provided, reads from weekly-release.md frontmatter"
                exit 0
                ;;
            *)
                log_error "Unknown option: $1"
                exit 1
                ;;
        esac
    done

    # If URL provided, parse it
    if [ -n "$slack_url" ]; then
        log_info "Parsing Slack URL..."
        local parsed=$(parse_slack_url "$slack_url")
        channel_id=$(echo "$parsed" | jq -r '.channel_id // ""')
        thread_ts=$(echo "$parsed" | jq -r '.message_ts // ""')
    fi

    # If still no channel/thread, try reading from weekly-release.md
    if [ -z "$channel_id" ] || [ -z "$thread_ts" ]; then
        local release_file="$SCRIPT_DIR/weekly-release.md"
        if [ -f "$release_file" ]; then
            log_info "Reading Slack thread info from weekly-release.md..."
            # Extract from YAML frontmatter
            channel_id=$(grep "^slack_channel_id:" "$release_file" | sed 's/slack_channel_id: *"//' | sed 's/"$//')
            thread_ts=$(grep "^slack_thread_ts:" "$release_file" | sed 's/slack_thread_ts: *"//' | sed 's/"$//')
        fi
    fi

    # Validate we have what we need
    if [ -z "$channel_id" ] || [ -z "$thread_ts" ]; then
        log_error "Could not determine Slack channel and thread."
        log_error "Provide --url, --channel + --thread-ts, or ensure weekly-release.md has slack_thread_url"
        exit 1
    fi

    log_info "Channel: $channel_id, Thread: $thread_ts"

    # Check approvals
    local approvals=$(check_approvals "$channel_id" "$thread_ts")

    if [ $? -ne 0 ]; then
        exit 1
    fi

    # Output results
    if [ "$output_format" = "json" ]; then
        echo "$approvals"
    else
        print_approval_status "$approvals"
        echo ""
        echo "JSON Output:"
        echo "$approvals" | jq .
    fi
}

# Run main if script is executed directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi

#!/bin/bash
# Common utility functions for release automation

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LIB_DIR="$SCRIPT_DIR/lib"
CONFIG_DIR="$SCRIPT_DIR/config"
TEMPLATE_DIR="$SCRIPT_DIR/templates"
OUTPUT_DIR="$SCRIPT_DIR/output"

# Create output directory if it doesn't exist
mkdir -p "$OUTPUT_DIR"

# Logging functions (all output to stderr to avoid mixing with function return values)
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1" >&2
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1" >&2
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1" >&2
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
}

# Check if required commands exist
check_required_commands() {
    local missing_commands=()

    for cmd in "$@"; do
        if ! command -v "$cmd" &> /dev/null; then
            missing_commands+=("$cmd")
        fi
    done

    if [ ${#missing_commands[@]} -gt 0 ]; then
        log_error "Missing required commands: ${missing_commands[*]}"
        log_info "Please install missing commands and try again"
        return 1
    fi

    return 0
}

# Parse GitHub URL to extract org and repo
parse_github_url() {
    local url="$1"
    # Remove trailing .git if present
    url="${url%.git}"
    # Extract org/repo from URL
    # Handles both https://github.com/org/repo and git@github.com:org/repo
    if [[ "$url" =~ github\.com[:/]([^/]+)/([^/]+)$ ]]; then
        echo "${BASH_REMATCH[1]}/${BASH_REMATCH[2]}"
        return 0
    else
        return 1
    fi
}

# Get repository name from URL
get_repo_name() {
    local url="$1"
    # Extract just the repository name
    if [[ "$url" =~ /([^/]+)/?$ ]]; then
        echo "${BASH_REMATCH[1]%.git}"
        return 0
    else
        return 1
    fi
}

# Date formatting utilities
get_current_date() {
    date +"%Y-%m-%d"
}

get_formatted_date() {
    # Returns DD-MM-YYYY format
    date +"%d-%m-%Y"
}

get_tag_date() {
    # Returns DD-mon-YYYY format for tags (e.g., 15-dec-2024)
    date +"%d-%b-%Y" | tr '[:upper:]' '[:lower:]'
}

get_day_of_week() {
    date +"%A"
}

get_month_name() {
    date +"%B"
}

# Read repositories from config file
read_repositories() {
    local config_file="$CONFIG_DIR/repositories.txt"

    if [ ! -f "$config_file" ]; then
        log_error "Configuration file not found: $config_file"
        return 1
    fi

    # Read non-comment, non-empty lines
    grep -v "^#" "$config_file" | grep -v "^$"
}

# Read user mapping from JSON
read_user_mapping() {
    local config_file="$CONFIG_DIR/user-mapping.json"

    if [ ! -f "$config_file" ]; then
        log_error "User mapping file not found: $config_file"
        return 1
    fi

    cat "$config_file"
}

# Get GitHub username for a display name
get_github_username() {
    local name="$1"
    local mapping=$(read_user_mapping)

    echo "$mapping" | jq -r --arg name "$name" '.users[] | select(.name == $name) | .github_username'
}

# Get display name for a GitHub username
get_display_name() {
    local github_username="$1"
    local mapping=$(read_user_mapping)

    local display_name=$(echo "$mapping" | jq -r --arg username "$github_username" '.users[] | select(.github_username == $username) | .name')

    if [ -z "$display_name" ] || [ "$display_name" = "null" ]; then
        echo "$github_username"
    else
        echo "$display_name"
    fi
}

# Get Slack user ID for a name
get_slack_id() {
    local name="$1"
    local mapping=$(read_user_mapping)

    echo "$mapping" | jq -r --arg name "$name" '.users[] | select(.name == $name) | .slack_id // empty'
}

# Get Slack user ID for a GitHub username
get_slack_id_by_github() {
    local github_username="$1"
    local mapping=$(read_user_mapping)

    echo "$mapping" | jq -r --arg username "$github_username" '.users[] | select(.github_username == $username) | .slack_id // empty'
}

# Interactive selection menu
select_from_list() {
    local prompt="$1"
    shift
    local options=("$@")

    echo "$prompt" >&2
    for i in "${!options[@]}"; do
        echo "  $((i+1)). ${options[$i]}" >&2
    done

    echo -n "Enter selection (comma-separated numbers): " >&2
    read -r selection

    # Parse selection
    IFS=',' read -ra selected_indices <<< "$selection"
    local selected_items=()

    for index in "${selected_indices[@]}"; do
        index=$(echo "$index" | xargs) # Trim whitespace
        if [[ "$index" =~ ^[0-9]+$ ]] && [ "$index" -ge 1 ] && [ "$index" -le "${#options[@]}" ]; then
            selected_items+=("${options[$((index-1))]}")
        fi
    done

    # Return selected items as JSON array
    printf '%s\n' "${selected_items[@]}" | jq -R . | jq -s .
}

# Write output to file with timestamp
write_output() {
    local filename="$1"
    local content="$2"
    local output_file="$OUTPUT_DIR/$filename"

    echo "$content" > "$output_file"
    log_info "Output written to: $output_file" >&2
    echo "$output_file"
}

# Check if GitHub CLI is authenticated
check_gh_auth() {
    if ! gh auth status &> /dev/null; then
        log_error "GitHub CLI is not authenticated"
        log_info "Please run: gh auth login"
        return 1
    fi
    return 0
}

# Check if SLACK_BOT_TOKEN is set in environment
check_slack_token() {
    if [ -z "$SLACK_BOT_TOKEN" ]; then
        log_error "SLACK_BOT_TOKEN is not set in environment"
        log_error "This token is required for Slack notifications and approval tracking"
        log_info ""
        log_info "To set the token:"
        log_info "  export SLACK_BOT_TOKEN='xoxb-your-token-here'"
        log_info ""
        log_info "Or add it to your shell profile (~/.bashrc, ~/.zshrc)"
        return 1
    fi

    # Basic validation - should start with xoxb-
    if [[ ! "$SLACK_BOT_TOKEN" =~ ^xoxb- ]]; then
        log_warning "SLACK_BOT_TOKEN doesn't look like a bot token (should start with xoxb-)"
    fi

    return 0
}

# Validate JSON
validate_json() {
    local json="$1"
    if ! echo "$json" | jq . &> /dev/null; then
        return 1
    fi
    return 0
}

# Export functions for use in other scripts
export -f log_info log_success log_warning log_error
export -f check_required_commands
export -f parse_github_url get_repo_name
export -f get_current_date get_formatted_date get_tag_date get_day_of_week get_month_name
export -f read_repositories read_user_mapping
export -f get_github_username get_display_name get_slack_id get_slack_id_by_github
export -f select_from_list write_output
export -f check_gh_auth check_slack_token validate_json

# Export variables
export SCRIPT_DIR LIB_DIR CONFIG_DIR TEMPLATE_DIR OUTPUT_DIR
export RED GREEN YELLOW BLUE NC

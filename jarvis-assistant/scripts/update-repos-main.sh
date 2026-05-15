#!/bin/bash

# Update main branch of all repos in repos/ directory
# Processes repos in parallel batches of 10

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPOS_DIR="$(dirname "$SCRIPT_DIR")/repos"
BATCH_SIZE=10

if [ ! -d "$REPOS_DIR" ]; then
    echo "Error: repos directory not found at $REPOS_DIR"
    exit 1
fi

# Create temp directory for results
TEMP_DIR=$(mktemp -d)
trap "rm -rf $TEMP_DIR" EXIT

# Function to update a single repo
update_repo() {
    local repo_path="$1"
    local repo_name=$(basename "$repo_path")
    local result_file="$TEMP_DIR/$repo_name.result"

    # Check if it's a git repo
    if [ ! -d "$repo_path/.git" ]; then
        echo "skipped:not_git" > "$result_file"
        return
    fi

    cd "$repo_path" || {
        echo "failed:cd_error" > "$result_file"
        return
    }

    # Fetch latest
    if ! git fetch origin &>/dev/null; then
        echo "failed:fetch" > "$result_file"
        return
    fi

    # Checkout main
    if ! git checkout main &>/dev/null; then
        echo "failed:checkout" > "$result_file"
        return
    fi

    # Pull latest
    if ! git pull origin main &>/dev/null; then
        echo "failed:pull" > "$result_file"
        return
    fi

    echo "success" > "$result_file"
}

echo "Updating main branch for all repos in $REPOS_DIR"
echo "=================================================="
echo "Batch size: $BATCH_SIZE"
echo ""

# Collect all repo paths
repo_paths=()
for repo_path in "$REPOS_DIR"/*; do
    if [ -d "$repo_path" ]; then
        repo_paths+=("$repo_path")
    fi
done

total_repos=${#repo_paths[@]}
echo "Found $total_repos repositories"
echo ""

# Process repos in batches
batch_num=0
for ((i=0; i<total_repos; i+=BATCH_SIZE)); do
    batch_num=$((batch_num + 1))
    batch_end=$((i + BATCH_SIZE))
    if [ $batch_end -gt $total_repos ]; then
        batch_end=$total_repos
    fi

    echo "Processing batch $batch_num (repos $((i+1))-$batch_end)..."

    # Start parallel updates for this batch
    pids=()
    for ((j=i; j<batch_end; j++)); do
        update_repo "${repo_paths[$j]}" &
        pids+=($!)
    done

    # Wait for all processes in this batch to complete
    for pid in "${pids[@]}"; do
        wait "$pid"
    done

    echo "  Batch $batch_num complete"
done

echo ""
echo "=================================================="
echo "Results:"
echo ""

# Collect results
failed_repos=()
updated_repos=()
skipped_repos=()

for repo_path in "${repo_paths[@]}"; do
    repo_name=$(basename "$repo_path")
    result_file="$TEMP_DIR/$repo_name.result"

    if [ -f "$result_file" ]; then
        result=$(cat "$result_file")
        case "$result" in
            success)
                echo "  ✓ $repo_name"
                updated_repos+=("$repo_name")
                ;;
            skipped:*)
                echo "  ⊘ $repo_name - not a git repository"
                skipped_repos+=("$repo_name")
                ;;
            failed:fetch)
                echo "  ✗ $repo_name - failed to fetch"
                failed_repos+=("$repo_name")
                ;;
            failed:checkout)
                echo "  ✗ $repo_name - failed to checkout main"
                failed_repos+=("$repo_name")
                ;;
            failed:pull)
                echo "  ✗ $repo_name - failed to pull"
                failed_repos+=("$repo_name")
                ;;
            failed:*)
                echo "  ✗ $repo_name - failed"
                failed_repos+=("$repo_name")
                ;;
        esac
    else
        echo "  ? $repo_name - no result"
        failed_repos+=("$repo_name")
    fi
done

echo ""
echo "=================================================="
echo "Summary:"
echo "  Updated: ${#updated_repos[@]} repos"
echo "  Skipped: ${#skipped_repos[@]} repos"
echo "  Failed: ${#failed_repos[@]} repos"

if [ ${#failed_repos[@]} -gt 0 ]; then
    echo ""
    echo "Failed repos:"
    for repo in "${failed_repos[@]}"; do
        echo "  - $repo"
    done
    exit 1
fi

exit 0

#!/bin/bash

# Script to manage CodePipeline stage transitions
# Usage:
#   ./manage-codepipeline.sh status <pipeline-name>
#   ./manage-codepipeline.sh status --all-prod
#   ./manage-codepipeline.sh disable <pipeline-name> "reason" [--yes]
#   ./manage-codepipeline.sh disable --all-prod "reason" [--yes]
#   ./manage-codepipeline.sh enable <pipeline-name> [--yes]
#   ./manage-codepipeline.sh enable --all-prod [--yes]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
AWS_PROFILE="Developer-nonprod"
AWS_REGION="us-east-1"
PROD_PIPELINE_PREFIX="prod-"

# Function to get deploy stage for a pipeline
get_deploy_stage() {
    local pipeline_name=$1

    local stages=$(AWS_PROFILE=$AWS_PROFILE aws codepipeline get-pipeline \
        --name "$pipeline_name" \
        --region $AWS_REGION \
        --query 'pipeline.stages[].name' \
        --output text)

    if [ -z "$stages" ]; then
        echo ""
        return 1
    fi

    # Find stage with "Deploy" in name
    for stage in $stages; do
        if [[ $stage == *"Deploy"* ]]; then
            echo "$stage"
            return 0
        fi
    done

    # Otherwise use last stage
    echo "$stages" | awk '{print $NF}'
}

# Function to get pipeline transition status
get_pipeline_status() {
    local pipeline_name=$1

    local deploy_stage=$(get_deploy_stage "$pipeline_name")
    if [ -z "$deploy_stage" ]; then
        return 1
    fi

    AWS_PROFILE=$AWS_PROFILE aws codepipeline get-pipeline-state \
        --name "$pipeline_name" \
        --region $AWS_REGION \
        --query "stageStates[?stageName=='$deploy_stage'].inboundTransitionState | [0]" \
        --output json
}

# Function to check if pipeline is disabled
is_pipeline_disabled() {
    local pipeline_name=$1

    local status=$(get_pipeline_status "$pipeline_name")
    local enabled=$(echo "$status" | jq -r 'if .enabled == null then "true" else (.enabled | tostring) end')

    [ "$enabled" == "false" ]
}

# Function to disable a single pipeline (idempotent)
disable_pipeline() {
    local pipeline_name=$1
    local reason=$2

    echo -e "${YELLOW}Processing: $pipeline_name${NC}"

    local deploy_stage=$(get_deploy_stage "$pipeline_name")
    if [ -z "$deploy_stage" ]; then
        echo -e "  ${RED}✗ Failed to get pipeline stages${NC}"
        return 1
    fi

    # Check if already disabled
    if is_pipeline_disabled "$pipeline_name"; then
        echo -e "  ${GREEN}○ Already disabled (skipping)${NC}"
        return 0
    fi

    echo "  Disabling transition into stage: $deploy_stage"

    if AWS_PROFILE=$AWS_PROFILE aws codepipeline disable-stage-transition \
        --pipeline-name "$pipeline_name" \
        --stage-name "$deploy_stage" \
        --transition-type Inbound \
        --reason "$reason" \
        --region $AWS_REGION 2>&1 > /dev/null; then
        echo -e "  ${GREEN}✓ Successfully disabled${NC}"
        return 0
    else
        echo -e "  ${RED}✗ Failed to disable${NC}"
        return 1
    fi
}

# Function to enable a single pipeline (idempotent)
enable_pipeline() {
    local pipeline_name=$1

    echo -e "${YELLOW}Processing: $pipeline_name${NC}"

    local deploy_stage=$(get_deploy_stage "$pipeline_name")
    if [ -z "$deploy_stage" ]; then
        echo -e "  ${RED}✗ Failed to get pipeline stages${NC}"
        return 1
    fi

    # Check if already enabled
    if ! is_pipeline_disabled "$pipeline_name"; then
        echo -e "  ${GREEN}○ Already enabled (skipping)${NC}"
        return 0
    fi

    echo "  Enabling transition into stage: $deploy_stage"

    if AWS_PROFILE=$AWS_PROFILE aws codepipeline enable-stage-transition \
        --pipeline-name "$pipeline_name" \
        --stage-name "$deploy_stage" \
        --transition-type Inbound \
        --region $AWS_REGION 2>&1 > /dev/null; then
        echo -e "  ${GREEN}✓ Successfully enabled${NC}"
        return 0
    else
        echo -e "  ${RED}✗ Failed to enable${NC}"
        return 1
    fi
}

# Function to show status of a single pipeline
show_pipeline_status() {
    local pipeline_name=$1

    local deploy_stage=$(get_deploy_stage "$pipeline_name")
    if [ -z "$deploy_stage" ]; then
        echo -e "${RED}✗ $pipeline_name: Failed to get pipeline info${NC}"
        return 1
    fi

    local status=$(get_pipeline_status "$pipeline_name")
    local enabled=$(echo "$status" | jq -r 'if .enabled == null then "true" else (.enabled | tostring) end')
    local reason=$(echo "$status" | jq -r '.disabledReason // ""')
    local last_changed=$(echo "$status" | jq -r '.lastChangedAt // ""')

    if [ "$enabled" == "true" ]; then
        echo -e "${GREEN}✓ $pipeline_name: ENABLED${NC}"
    else
        echo -e "${RED}✗ $pipeline_name: DISABLED${NC}"
        if [ -n "$reason" ]; then
            echo -e "  Reason: $reason"
        fi
        if [ -n "$last_changed" ]; then
            echo -e "  Changed: $last_changed"
        fi
    fi
}

# Function to get all production pipelines
get_prod_pipelines() {
    AWS_PROFILE=$AWS_PROFILE aws codepipeline list-pipelines \
        --region $AWS_REGION \
        --query "pipelines[?starts_with(name, '$PROD_PIPELINE_PREFIX')].name" \
        --output text
}

# Show usage
show_usage() {
    echo "Usage:"
    echo "  $0 status <pipeline-name>"
    echo "  $0 status --all-prod"
    echo "  $0 disable <pipeline-name> \"reason\" [--yes]"
    echo "  $0 disable --all-prod \"reason\" [--yes]"
    echo "  $0 enable <pipeline-name> [--yes]"
    echo "  $0 enable --all-prod [--yes]"
    echo ""
    echo "Options:"
    echo "  --yes    Skip confirmation prompt (for non-interactive use)"
    echo ""
    echo "Examples:"
    echo "  $0 status prod-cbx1-rpa-backend-codepipeline"
    echo "  $0 status --all-prod"
    echo "  $0 disable prod-cbx1-rpa-backend-codepipeline \"Deployment freeze\""
    echo "  $0 disable prod-cbx1-rpa-backend-codepipeline \"Deployment freeze\" --yes"
    echo "  $0 disable --all-prod \"Emergency maintenance\" --yes"
    echo "  $0 enable prod-cbx1-rpa-backend-codepipeline"
    echo "  $0 enable prod-cbx1-rpa-backend-codepipeline --yes"
    echo "  $0 enable --all-prod --yes"
}

# Parse --yes flag
SKIP_CONFIRMATION=false
for arg in "$@"; do
    if [ "$arg" == "--yes" ]; then
        SKIP_CONFIRMATION=true
        break
    fi
done

# Main logic
if [ $# -lt 2 ]; then
    echo -e "${RED}Error: Insufficient arguments${NC}"
    show_usage
    exit 1
fi

ACTION=$1
TARGET=$2

case $ACTION in
    status)
        if [ "$TARGET" == "--all-prod" ]; then
            # Show status of all production pipelines
            echo -e "${YELLOW}Fetching production pipelines...${NC}"
            PIPELINES=$(get_prod_pipelines)

            if [ -z "$PIPELINES" ]; then
                echo -e "${RED}No production pipelines found${NC}"
                exit 1
            fi

            echo ""
            for pipeline in $PIPELINES; do
                show_pipeline_status "$pipeline"
            done
        else
            # Show status of single pipeline
            PIPELINE_NAME=$TARGET
            show_pipeline_status "$PIPELINE_NAME"
        fi
        ;;

    disable)
        if [ "$TARGET" == "--all-prod" ]; then
            # Disable all production pipelines
            if [ -z "$3" ]; then
                echo -e "${RED}Error: Reason required for disabling pipelines${NC}"
                show_usage
                exit 1
            fi

            REASON=$3

            echo -e "${YELLOW}Fetching production pipelines...${NC}"
            PIPELINES=$(get_prod_pipelines)

            if [ -z "$PIPELINES" ]; then
                echo -e "${RED}No production pipelines found${NC}"
                exit 1
            fi

            echo -e "${GREEN}Found pipelines:${NC}"
            echo "$PIPELINES" | tr '\t' '\n'
            echo ""

            if [ "$SKIP_CONFIRMATION" = false ]; then
                read -p "Disable all these pipelines? (yes/no): " CONFIRM
                if [ "$CONFIRM" != "yes" ]; then
                    echo -e "${YELLOW}Operation cancelled${NC}"
                    exit 0
                fi
            else
                echo -e "${YELLOW}Skipping confirmation (--yes flag provided)${NC}"
            fi

            echo ""
            SUCCESS=0
            FAILED=0

            for pipeline in $PIPELINES; do
                if disable_pipeline "$pipeline" "$REASON"; then
                    ((SUCCESS++))
                else
                    ((FAILED++))
                fi
                echo ""
            done

            echo -e "${GREEN}=======================================${NC}"
            echo -e "${GREEN}Summary: Success=$SUCCESS, Failed=$FAILED${NC}"
            echo -e "${GREEN}=======================================${NC}"

            [ $FAILED -gt 0 ] && exit 1
        else
            # Disable single pipeline
            PIPELINE_NAME=$TARGET

            if [ -z "$3" ]; then
                echo -e "${RED}Error: Reason required for disabling pipeline${NC}"
                show_usage
                exit 1
            fi

            REASON=$3

            echo -e "${YELLOW}Reason: $REASON${NC}"
            echo ""

            if [ "$SKIP_CONFIRMATION" = false ]; then
                read -p "Disable $PIPELINE_NAME? (yes/no): " CONFIRM
                if [ "$CONFIRM" != "yes" ]; then
                    echo -e "${YELLOW}Operation cancelled${NC}"
                    exit 0
                fi
            else
                echo -e "${YELLOW}Skipping confirmation (--yes flag provided)${NC}"
            fi

            echo ""
            disable_pipeline "$PIPELINE_NAME" "$REASON"
        fi
        ;;

    enable)
        if [ "$TARGET" == "--all-prod" ]; then
            # Enable all production pipelines
            echo -e "${YELLOW}Fetching production pipelines...${NC}"
            PIPELINES=$(get_prod_pipelines)

            if [ -z "$PIPELINES" ]; then
                echo -e "${RED}No production pipelines found${NC}"
                exit 1
            fi

            echo -e "${GREEN}Found pipelines:${NC}"
            echo "$PIPELINES" | tr '\t' '\n'
            echo ""

            if [ "$SKIP_CONFIRMATION" = false ]; then
                read -p "Enable all these pipelines? (yes/no): " CONFIRM
                if [ "$CONFIRM" != "yes" ]; then
                    echo -e "${YELLOW}Operation cancelled${NC}"
                    exit 0
                fi
            else
                echo -e "${YELLOW}Skipping confirmation (--yes flag provided)${NC}"
            fi

            echo ""
            SUCCESS=0
            FAILED=0

            for pipeline in $PIPELINES; do
                if enable_pipeline "$pipeline"; then
                    ((SUCCESS++))
                else
                    ((FAILED++))
                fi
                echo ""
            done

            echo -e "${GREEN}=======================================${NC}"
            echo -e "${GREEN}Summary: Success=$SUCCESS, Failed=$FAILED${NC}"
            echo -e "${GREEN}=======================================${NC}"

            [ $FAILED -gt 0 ] && exit 1
        else
            # Enable single pipeline
            PIPELINE_NAME=$TARGET

            if [ "$SKIP_CONFIRMATION" = false ]; then
                read -p "Enable $PIPELINE_NAME? (yes/no): " CONFIRM
                if [ "$CONFIRM" != "yes" ]; then
                    echo -e "${YELLOW}Operation cancelled${NC}"
                    exit 0
                fi
            else
                echo -e "${YELLOW}Skipping confirmation (--yes flag provided)${NC}"
            fi

            echo ""
            enable_pipeline "$PIPELINE_NAME"
        fi
        ;;

    *)
        echo -e "${RED}Error: Invalid action '$ACTION'${NC}"
        show_usage
        exit 1
        ;;
esac

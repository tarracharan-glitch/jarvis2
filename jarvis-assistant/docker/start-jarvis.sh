#!/bin/bash

# Jarvis Docker Container Launcher
# Usage: ./start-jarvis.sh [--term] [--build] [--recreate] [--yolo]

AUTO_START_JARVIS=true
FORCE_BUILD=false
FORCE_RECREATE=false
YOLO_MODE=false

# Generate random instance ID for parallel containers
INSTANCE_ID=$(openssl rand -hex 4)

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --term)
            AUTO_START_JARVIS=false
            shift
            ;;
        --build)
            FORCE_BUILD=true
            shift
            ;;
        --recreate)
            FORCE_RECREATE=true
            shift
            ;;
        --yolo)
            YOLO_MODE=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: $0 [--term] [--build] [--recreate] [--yolo]"
            exit 1
            ;;
    esac
done

echo "🤖 Starting Jarvis Assistant (Instance: $INSTANCE_ID)..."

# Check if Docker is running
if ! docker info > /dev/null 2>&1; then
    echo "❌ Docker is not running. Please start Docker Desktop first."
    exit 1
fi

# Handle recreation strategy
if [ "$FORCE_RECREATE" = true ]; then
    echo "🔄 Force recreating containers..."
    docker compose down
fi

# Handle build strategy
if [ "$FORCE_BUILD" = true ]; then
    echo "🏗️  Force rebuilding Jarvis container..."
    docker compose build --build-arg CACHEBUST=$(date +%s)
elif ! docker image inspect jarvis:latest > /dev/null 2>&1; then
    echo "🏗️  Building Jarvis container for the first time..."
    docker compose build
fi

# Start the container with unique instance ID
echo "🚀 Launching Jarvis..."
CONTAINER_NAME="jarvis-assistant-$INSTANCE_ID"

# Build Claude command with YOLO mode if requested
CLAUDE_CMD="claude"
if [ "$YOLO_MODE" = true ]; then
    echo "⚠️  YOLO MODE ENABLED - Skipping permission checks!"
    CLAUDE_CMD="claude --dangerously-skip-permissions"
fi

# Run the container using docker compose
if [ "$AUTO_START_JARVIS" = true ]; then
    # Interactive mode for Jarvis
    echo "🎯 Starting Jarvis in container: $CONTAINER_NAME"
    docker compose run --rm --service-ports --name "$CONTAINER_NAME" jarvis $CLAUDE_CMD
else
    # Interactive bash terminal
    echo "🖥️  Starting bash terminal in container: $CONTAINER_NAME"
    docker compose run --rm --service-ports --name "$CONTAINER_NAME" jarvis /bin/bash
fi

echo "👋 Jarvis session ended."
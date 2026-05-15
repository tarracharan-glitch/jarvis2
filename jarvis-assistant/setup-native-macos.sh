#!/bin/bash

# Jarvis Native macOS Setup Script
# Audits your environment and installs missing tools for native execution

# Note: Not using 'set -e' because check_tool returns 1 for missing tools
# and we want to continue checking all tools, not exit on first missing one

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo "🤖 Jarvis Native macOS Setup"
echo "============================"
echo ""

# Track what needs installation
MISSING_TOOLS=()
INSTALLED_TOOLS=()

# Function to check if a command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check tool version
check_tool() {
    local tool_name=$1
    local command_check=$2
    local brew_package=${3:-$tool_name}

    echo -n "Checking $tool_name... "
    if command_exists "$command_check"; then
        echo -e "${GREEN}✓ installed${NC}"
        INSTALLED_TOOLS+=("$tool_name")
        return 0
    else
        echo -e "${RED}✗ missing${NC}"
        MISSING_TOOLS+=("$brew_package")
        return 1
    fi
}

echo "📋 Auditing Development Environment"
echo "-----------------------------------"

# Check Homebrew first (critical)
if ! command_exists brew; then
    echo -e "${RED}✗ Homebrew is not installed${NC}"
    echo ""
    echo "Homebrew is required for tool installation."
    echo "Install it from: https://brew.sh/"
    echo ""
    echo "Run this command:"
    echo '/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    exit 1
else
    echo -e "Homebrew... ${GREEN}✓ installed${NC}"
fi

echo ""
echo "🔍 Checking Essential Tools:"
echo "----------------------------"

# Essential development tools
check_tool "Git" "git"
check_tool "curl" "curl"
check_tool "wget" "wget"
check_tool "jq (JSON processor)" "jq"
check_tool "vim" "vim"

echo ""
echo "🔍 Checking Language Runtimes:"
echo "------------------------------"

# Node.js (check for version 20+)
if command_exists node; then
    NODE_VERSION=$(node --version | cut -d'v' -f2 | cut -d'.' -f1)
    if [ "$NODE_VERSION" -ge 20 ]; then
        echo -e "Node.js (v$NODE_VERSION)... ${GREEN}✓ installed${NC}"
        INSTALLED_TOOLS+=("Node.js")
    else
        echo -e "Node.js (v$NODE_VERSION)... ${YELLOW}⚠ version < 20 (upgrade recommended)${NC}"
        MISSING_TOOLS+=("node@20")
    fi
else
    echo -e "Node.js... ${RED}✗ missing${NC}"
    MISSING_TOOLS+=("node@20")
fi

# Python3
if command_exists python3; then
    PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
    echo -e "Python 3 ($PYTHON_VERSION)... ${GREEN}✓ installed${NC}"
    INSTALLED_TOOLS+=("Python3")
else
    echo -e "Python 3... ${RED}✗ missing${NC}"
    MISSING_TOOLS+=("python@3.11")
fi

# Java (check for version 21)
if command_exists java; then
    JAVA_VERSION=$(java -version 2>&1 | head -n 1 | cut -d'"' -f2 | cut -d'.' -f1)
    echo -e "Java (v$JAVA_VERSION)... ${GREEN}✓ installed${NC}"
    INSTALLED_TOOLS+=("Java")
    if [ "$JAVA_VERSION" -lt 21 ]; then
        echo -e "  ${YELLOW}⚠ Java 21 recommended for backend development${NC}"
    fi
else
    echo -e "Java... ${RED}✗ missing${NC}"
    MISSING_TOOLS+=("openjdk@21")
fi

echo ""
echo "🔍 Checking Build Tools:"
echo "------------------------"

check_tool "Maven" "mvn"
check_tool "npm" "npm" "node"

echo ""
echo "🔍 Checking Cloud & DevOps Tools:"
echo "----------------------------------"

check_tool "AWS CLI" "aws" "awscli"
check_tool "gcloud CLI" "gcloud" "google-cloud-sdk"
check_tool "Terraform" "terraform"
check_tool "GitHub CLI (gh)" "gh"
check_tool "Temporal CLI" "temporal" "temporal"

echo ""
echo "🔍 Checking Python Tools:"
echo "-------------------------"

check_tool "uv (Python package manager)" "uv"
check_tool "pip3" "pip3" "python@3.11"

echo ""
echo "🔍 Checking Additional Tools:"
echo "-----------------------------"

check_tool "yq (YAML processor)" "yq"
check_tool "Deno" "deno"

echo ""
echo "🔍 Checking AI/Automation Tools:"
echo "---------------------------------"

check_tool "Claude Code CLI" "claude" "@anthropic-ai/claude-code"

# Playwright - check if npm package is installed
echo -n "Checking Playwright... "
if npm list -g playwright 2>/dev/null | grep -q playwright; then
    echo -e "${GREEN}✓ installed${NC}"
    INSTALLED_TOOLS+=("Playwright")
else
    echo -e "${RED}✗ missing${NC}"
    MISSING_TOOLS+=("playwright@npm")
fi

echo ""
echo "═══════════════════════════════════════"
echo "📊 Audit Summary"
echo "═══════════════════════════════════════"
echo ""
echo -e "${GREEN}✓ Installed tools: ${#INSTALLED_TOOLS[@]}${NC}"
echo -e "${RED}✗ Missing tools: ${#MISSING_TOOLS[@]}${NC}"
echo ""

# If everything is installed
if [ ${#MISSING_TOOLS[@]} -eq 0 ]; then
    echo -e "${GREEN}🎉 All tools are installed! You're ready to run Jarvis natively.${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Close the Docker container (exit)"
    echo "  2. Navigate to jarvis-assistant directory"
    echo "  3. Run: claude"
    echo ""
    exit 0
fi

# If tools are missing, offer to install
echo "Missing tools:"
for tool in "${MISSING_TOOLS[@]}"; do
    echo "  - $tool"
done
echo ""

# Ask user if they want to install
read -p "Would you like to install missing tools now? (y/n) " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Installation cancelled. You can install manually using:"
    echo ""
    for tool in "${MISSING_TOOLS[@]}"; do
        echo "  brew install $tool"
    done
    echo ""
    exit 0
fi

# Install missing tools
echo ""
echo "🚀 Installing Missing Tools"
echo "============================"
echo ""

for tool in "${MISSING_TOOLS[@]}"; do
    echo -e "${BLUE}Installing $tool...${NC}"

    # Special handling for npm packages
    if [[ "$tool" == "@anthropic-ai/claude-code" ]]; then
        npm install -g "$tool" || echo -e "${YELLOW}⚠ Failed to install $tool${NC}"
    elif [[ "$tool" == "playwright@npm" ]]; then
        npm install -g playwright && npx playwright install chromium || echo -e "${YELLOW}⚠ Failed to install $tool${NC}"
    elif [[ "$tool" == "node@20" ]]; then
        brew install node@20 && brew link node@20 || echo -e "${YELLOW}⚠ Failed to install $tool${NC}"
    else
        brew install "$tool" || echo -e "${YELLOW}⚠ Failed to install $tool${NC}"
    fi
done

echo ""
echo -e "${GREEN}✓ Installation complete!${NC}"
echo ""

# Final verification
echo "🔍 Verifying installations..."
echo ""

ALL_GOOD=true
for tool in "${MISSING_TOOLS[@]}"; do
    # Extract command name from brew package name
    CMD_NAME=$(echo "$tool" | cut -d'@' -f1 | cut -d'/' -f2)

    # Special verification for npm packages
    if [[ "$tool" == "playwright@npm" ]]; then
        if npm list -g playwright 2>/dev/null | grep -q playwright; then
            echo -e "playwright... ${GREEN}✓${NC}"
        else
            echo -e "playwright... ${RED}✗ still missing${NC}"
            ALL_GOOD=false
        fi
    elif command_exists "$CMD_NAME"; then
        echo -e "$CMD_NAME... ${GREEN}✓${NC}"
    else
        echo -e "$CMD_NAME... ${RED}✗ still missing${NC}"
        ALL_GOOD=false
    fi
done

echo ""
if [ "$ALL_GOOD" = true ]; then
    echo -e "${GREEN}🎉 Setup complete! All tools verified.${NC}"
    echo ""
    echo "Next steps:"
    echo "  1. Exit the Docker container: exit"
    echo "  2. Navigate to jarvis-assistant directory on your host"
    echo "  3. Run: claude"
    echo ""
    echo "For Playwright browser setup, run:"
    echo "  npx playwright install chromium"
    echo ""
else
    echo -e "${YELLOW}⚠ Some tools failed to install. Please install manually.${NC}"
fi

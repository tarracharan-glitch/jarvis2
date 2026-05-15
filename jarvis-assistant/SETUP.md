# Jarvis Setup Guide

Welcome to Jarvis! This guide will help you set up your personal instance of the AI assistant system.

## Overview

Jarvis uses a **shared infrastructure with personal workspaces** pattern:
- **Shared**: Commands, roles, documentation, workflows (committed to git)
- **Personal**: Your tasks, research, journal, configs, repositories (gitignored)
- **Mixed**: Some directories have `personal/` subdirectories for user-specific content alongside shared files

## Quick Start

### 1. Clone and Navigate
```bash
git clone <repository-url>
cd jarvis-assistant
```

### 2. Setup Development Environment

**macOS (Recommended):**
```bash
./setup-native-macos.sh
```

This script will:
- Audit your existing tools
- Identify what's missing
- Offer to install missing tools via Homebrew
- Verify installations

**Linux/Windows:** See [Manual Installation](#manual-installation) section below.

**Docker (Optional):** If you prefer an isolated environment, see `docker/README.md`.

### 3. Create Personal Configuration

Copy templates to your personal workspace:

```bash
# Create personal config
cp templates/config-template.yaml docs/personal/config.yaml

# Create personal PR review rules
cp templates/pr-review-rules-template.md docs/personal/pr-review-rules.md
```

### 3. Edit Your Configuration

Edit `docs/personal/config.yaml` with your preferences:
```yaml
user:
  name: "Your Name"
  timezone: "UTC"  # or IST, PST, EST, etc.

aws:
  default_profile: "your-profile"
  prod_profile: "your-prod-profile"
```

### 4. Configure MCP Integrations (Optional)

If you need external integrations (MongoDB, CloudWatch, Notion, etc.):
```bash
cp .mcp.json.example .mcp.json
# Edit .mcp.json with your credentials
```

**Warning**: Never commit `.mcp.json` - it contains sensitive credentials and is gitignored.

### 5. Create Personal Directories

Jarvis will auto-create these as needed, but you can create them upfront:
```bash
# Entirely personal directories (will be gitignored)
mkdir -p tasks research journal debugging-sessions repos exports

# Personal subdirectories in mixed directories (already exist)
# - .claude/commands/personal/
# - docs/personal/
# - learnings/personal/
```

### 6. Start Using Jarvis

Launch Claude Code in the jarvis-assistant directory:
```bash
claude
```

Try a command:
```
/r-list              # List available roles
/c-daily            # Start daily journal
/r-backend          # Switch to backend engineer role
```

---

## Directory Structure

```
jarvis-assistant/
├── .claude/commands/        # Slash commands
│   ├── r-*.md              # Shared roles (committed)
│   ├── c-*.md              # Shared workflows (committed)
│   └── personal/           # Your custom commands (gitignored)
│
├── docs/                    # Documentation
│   ├── *.md                # Shared guides (committed)
│   └── personal/           # Your notes & config (gitignored)
│       ├── config.yaml
│       ├── pr-review-rules.md
│       └── notes.md
│
├── learnings/              # Learning sessions
│   ├── *.md                # Shared learnings (committed)
│   └── personal/           # Your learnings (gitignored)
│
├── tasks/                   # Task management (gitignored except templates/)
│   ├── templates/          # Task templates (committed)
│   └── *.md                # Your actual tasks (gitignored)
│
├── research/               # Research sessions (gitignored)
├── journal/                # Daily journals (gitignored)
├── debugging-sessions/     # Debug logs (gitignored)
├── repos/                  # Code repositories (gitignored)
├── exports/                # Data exports (gitignored)
└── templates/              # Starter templates (committed)
```

---

## What's Shared vs Personal

### Shared (Committed to Git)
✅ Role definitions (`.claude/commands/r-*.md`)
✅ Workflow commands (`.claude/commands/c-*.md`)
✅ Documentation guides (`docs/*.md`)
✅ Templates (`templates/`, `tasks/templates/`)
✅ Team learnings (`learnings/*.md`)

### Personal (Gitignored)
**Mixed Directories** (use `personal/` subdirectory):
🔒 Your configuration (`docs/personal/config.yaml`)
🔒 Your PR review rules (`docs/personal/pr-review-rules.md`)
🔒 Your notes (`docs/personal/notes.md`)
🔒 Your learnings (`learnings/personal/`)
🔒 Your custom commands (`.claude/commands/personal/`)

**Entirely Personal Directories** (whole directory gitignored):
🔒 Your tasks (`tasks/` - except `tasks/templates/`)
🔒 Your research (`research/`)
🔒 Your journal (`journal/`)
🔒 Your debug sessions (`debugging-sessions/`)
🔒 Your repositories (`repos/`)
🔒 Your exports (`exports/`)
🔒 MCP credentials (`.mcp.json`)

---

## Creating Personal Commands

Want to experiment with a new command before sharing it?

1. Create in `.claude/commands/personal/`:
   ```bash
   cp templates/command-template.md .claude/commands/personal/my-command.md
   ```

2. Edit and test locally (your command shadows shared ones with same name)

3. When ready to share:
   ```bash
   mv .claude/commands/personal/my-command.md .claude/commands/my-command.md
   git add .claude/commands/my-command.md
   git commit -m "feat: add my-command for X"
   ```

---

## Creating Personal Roles

Same pattern as commands - create in `.claude/commands/personal/`:

```bash
# Copy an existing role as starting point
cp .claude/commands/r-backend.md .claude/commands/personal/r-my-role.md

# Or start from template
cp templates/command-template.md .claude/commands/personal/r-my-role.md
```

Test with `/r-my-role`, then move to shared when ready.

---

## Working with Tasks

### Create a New Task
```bash
cp tasks/templates/task-template.md tasks/$(date +%Y%m%d)_task-name.md
```

### Use Task Command
```
/c-task             # Interactive task workflow orchestrator
```

---

## Daily Journal

### Create Today's Journal
```
/c-daily            # Loads daily journal context
```

Or manually:
```bash
cp templates/journal-template.md journal/$(date +%d%b%Y).md
```

---

## Contributing Improvements

When you discover useful patterns or improvements:

1. **Update shared documentation** (if generally useful):
   ```bash
   # Update a shared guide
   vim docs/git-workflow-guide.md

   # Or create new shared learning
   vim learnings/new-pattern.md
   ```

2. **Submit a PR** for team to benefit:
   ```bash
   git checkout -b feature/improve-docs
   git add docs/git-workflow-guide.md
   git commit -m "docs: add new git worktree pattern"
   git push origin feature/improve-docs
   gh pr create
   ```

3. **Keep personal work private** - it stays in `personal/` subdirectories

---

## Command Priority System

When you invoke `/command-name`, Jarvis searches in order:

1. `.claude/commands/personal/command-name.md` (your override)
2. `.claude/commands/command-name.md` (shared default)

This allows you to:
- Test local changes without affecting team
- Temporarily override shared commands
- Gradually refine before contributing back

---

## Key Design Principles

### 1. No Information Duplication
- One authoritative source per piece of info
- Reference, don't copy
- Prevents inconsistencies

### 2. Scalable Documentation
- Use patterns and categories
- "How to find" > exhaustive lists
- Stays relevant as system grows

### 3. Reference Over Specifics
- Point to locations vs listing contents
- Self-documenting structure

### 4. Learn and Evolve
- Capture patterns from every session
- Update role commands with learnings
- System improves over time

---

## Common Workflows

### PR Review with Personal Rules
```
/c-pr-review <PR-NUMBER>
```
Automatically loads your `docs/personal/pr-review-rules.md` if present.

### Git Worktree for Feature Work
```bash
# Main worktree stays on main
cd repos/python-backend
git worktree add ../python-backend-cb-1234 -b feature/CB-1234-description

# Work in feature worktree
cd ../python-backend-cb-1234
# ... make changes ...

# After PR merged, remove worktree
cd ../python-backend
git worktree remove python-backend-cb-1234
```

### Task Management
```
/c-task             # Interactive workflow orchestrator
```

---

## Environment Variables

### JARVIS_HOME

All paths in Jarvis documentation use `${JARVIS_HOME}` to reference the Jarvis assistant root directory.

**Behavior:**
- If `JARVIS_HOME` is set → uses that path
- If not set → defaults to current working directory (pwd)

**Setup:**
```bash
# Native (optional - defaults to pwd when running from jarvis-assistant/)
export JARVIS_HOME="/path/to/jarvis-assistant"

# Docker (set in container)
export JARVIS_HOME="/home/jarvis/jarvis-assistant"
```

**Usage in commands:**
```bash
# Explicit with fallback
cd "${JARVIS_HOME:-$(pwd)}/repos/python-backend"

# Or simply (when running from jarvis-assistant/)
cd repos/python-backend
```

---

## Manual Installation

If you're on Linux or Windows (WSL), or prefer manual setup on macOS:

### Required Tools

**Core Runtimes:**
- Node.js 20+ ([nodejs.org](https://nodejs.org))
- Python 3.10+ ([python.org](https://python.org))
- Java 21+ ([adoptium.net](https://adoptium.net))

**Build Tools:**
- Maven ([maven.apache.org](https://maven.apache.org))
- Git ([git-scm.com](https://git-scm.com))

**Cloud CLIs:**
- AWS CLI v2 ([docs.aws.amazon.com/cli](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html))
- gcloud CLI ([cloud.google.com/sdk](https://cloud.google.com/sdk/docs/install))
- Terraform ([terraform.io](https://www.terraform.io/downloads))

**DevOps Tools:**
- GitHub CLI ([cli.github.com](https://cli.github.com))
- Temporal CLI ([docs.temporal.io](https://docs.temporal.io/cli))

**Utilities:**
- jq - JSON processor
- yq - YAML processor ([github.com/mikefarah/yq](https://github.com/mikefarah/yq))
- uv - Python package manager: `pip install uv`
- Deno - Runtime ([deno.land](https://deno.land))

**AI Tools:**
- Claude Code CLI: `npm install -g @anthropic-ai/claude-code`
- Playwright: `npx playwright install chromium`

---

## Docker Environment (Optional Alternative)

For an isolated, reproducible environment, Docker is available as an optional alternative to native execution.

See **📖 [docker/README.md](docker/README.md)** for Docker setup instructions.

**When to use Docker:**
- Need consistent environment across machines
- Want tool isolation from host system
- Testing in clean environment
- CI/CD pipelines

---

## Getting Help

- `/help` - Claude Code help
- Check `docs/` for workflow guides
- Read `CLAUDE.md` for core principles
- Explore `.claude/commands/` for available commands

---

## Troubleshooting

### Command Not Found
- Check both `.claude/commands/` and `.claude/commands/personal/`
- Ensure filename matches command (without leading slash)

### Personal Config Not Loading
- Verify path: `docs/personal/config.yaml`
- Check YAML syntax

### Git Tracking Personal Files
- Verify `.gitignore` contains `**/personal/`
- Run `git status` to check

### MCP Integration Issues
- Check `.mcp.json` credentials
- Verify MCP server is configured correctly
- See `.mcp.json.example` for reference

---

## Next Steps

1. **Customize your config** (`docs/personal/config.yaml`)
2. **Set up PR review rules** (`docs/personal/pr-review-rules.md`)
3. **Try a few commands** (`/r-list`, `/c-daily`)
4. **Create your first task** (`/c-task`)
5. **Explore existing roles** (`.claude/commands/r-*.md`)

---

**Welcome to the team! Your Jarvis instance is ready to evolve with your workflow.**

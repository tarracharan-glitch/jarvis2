# Jarvis - Adaptive Personal AI Assistant

An intelligent AI assistant framework built around Claude Code that learns, adapts, and evolves with your workflow. Create custom roles, extend functionality, and build an AI assistant tailored to your unique needs.

## 🚀 Starting Jarvis

### Basic Start
```bash
./start-jarvis.sh
```
Launches Jarvis in interactive mode with Claude Code ready to go.

### Advanced Options
```bash
# Start with just a terminal (no Claude Code)
./start-jarvis.sh --term

# Force rebuild the Docker image
./start-jarvis.sh --build

# Recreate containers from scratch
./start-jarvis.sh --recreate

# Combine options as needed
./start-jarvis.sh --build --recreate
```

### What Happens
- **Isolated Environment**: Each session gets a unique container instance
- **Persistent Data**: Your home directory, configs, and customizations persist
- **Full Access**: SSH keys, AWS credentials, and Docker socket mounted
- **Development Tools**: Pre-installed Node.js, Python, git, and more

## ✨ Core Features

### Role-Based Intelligence
- **Dynamic Role Creation**: `/r-[role]` switches contexts - create roles on-demand
- **Persistent Memory**: Roles evolve and remember patterns across sessions
- **Context Switching**: Seamless transition between different work modes

### Extensible Command System
- **Custom Commands**: Create slash commands for your specific workflows
- **Built-in Productivity**: `/c-daily` journaling, `/c-task` project management, and more
- **Naming Convention**: `c-` prefix for commands, `r-` prefix for roles
- **Organic Growth**: Command library expands based on your needs

### External Integrations
- **MCP Framework**: Connect to databases, APIs, and external services
- **Flexible Configuration**: Add integrations via `.mcp.json` configuration
- **Production Ready**: Direct access to your tools and systems

## 🧠 Self-Improvement & Task Management

**What makes Jarvis special**: It doesn't just assist - it learns, manages tasks, and improves itself.

### `/c-learn` - Session Learning
- Analyzes recent work to identify patterns and improvements
- Updates role definitions based on successful techniques
- Creates learning logs for reference and evolution tracking
- You decide what improvements to apply and where

### `/c-create` - Extend Functionality
- Interactive command creation wizard
- Build custom slash commands for repeated workflows
- Save time by automating your unique processes
- Commands integrate seamlessly with the existing system

### `/c-task` - Task Management
- 5-stage workflow for feature development (requirements → research → plan → implement → QA)
- Templates and scripts for task creation, tracking, and completion
- Separates active work from completed tasks
- Built-in task management framework

**Result**: Your Jarvis becomes uniquely yours - shaped by your work patterns, extended with your custom commands, and continuously improving based on your feedback.

## 🎯 Customization

### For Any Domain
Whether you're a developer, researcher, writer, analyst, or creator - Jarvis adapts:
- Create roles for your specific contexts (`/r-researcher`, `/r-backend`, `/r-qa-frontend`)
- Build commands for your workflows (`/c-daily`, `/c-task`, `/c-sync-jarvis`)
- Connect to your tools (databases, APIs, documentation systems)

### Getting Started
1. **Explore existing roles**: `/r-list` shows available roles (backend, QA, debugger, etc.)
2. **Try built-in commands**: `/c-daily` for journaling, `/c-task` for project management
3. **Create your first role**: `/r-[your-domain]` - Jarvis will help you define it
4. **Build a custom command**: `/c-create` for something you do repeatedly
5. **Connect your tools**: Add integrations to `.mcp.json`

## 📁 Project Structure

```
jarvis-assistant/
├── .claude/commands/     # Slash commands (c-* for commands, r-* for roles)
├── tasks/
│   ├── templates/       # Task management framework (committed)
│   ├── active/         # Active tasks (ignored)
│   └── completed/      # Completed tasks (ignored)
├── research/            # Research session outputs
├── journal/             # Daily journaling system
├── docs/               # Documentation and guides
└── .mcp.json           # External integrations config
```

## 🐳 Technical Foundation

**Docker Environment**
- Isolated, consistent workspace
- Persistent home directory across sessions
- Pre-configured development tools
- Full system access when needed

**Memory & Persistence**
- Cross-session role evolution stored in `CLAUDE.md`
- Command definitions persist in `.claude/commands/`
- Learning logs track system improvements
- All customizations survive container restarts

## 📚 Documentation

- `DOCKER_SETUP.md` - Complete Docker environment guide
- `jarvis-assistant/CLAUDE.md` - Advanced configuration and patterns
- `.claude/commands/` - Individual command documentation
- `research/` - Analysis reports and investigations

## 🐛 Issues & Feature Requests

Found a bug or have an idea? We'd love to hear from you!

```bash
# Report a bug
gh issue create --label bug

# Request a feature
gh issue create --label feature
```

See [CONTRIBUTING.md](CONTRIBUTING.md) for full guidelines.

---

**Jarvis grows with you.** Start with the basics, then watch as it learns your patterns, remembers your preferences, and becomes the AI assistant you actually want to use.
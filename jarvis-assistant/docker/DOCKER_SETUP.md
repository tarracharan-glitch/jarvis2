# Jarvis Docker Setup

## Overview
Run Jarvis in a containerized environment with full system permissions and access to your development tools.

## Quick Start
Run Jarvis with a single command:

```bash
./start-jarvis.sh
```

## Manual Docker Commands

### Build the container
```bash
docker-compose build
```

### Run Jarvis interactively (bash terminal)
```bash
./start-jarvis.sh --term
```

### Run Jarvis with Claude Code directly
```bash
./start-jarvis.sh
```

### Force rebuild the container
```bash
./start-jarvis.sh --build
```

## Container Features
- **Full system access**: Privileged mode for complete permissions
- **Home directory persistence**: Your Jarvis directory (`~/Documents/jarvis`) mounted as `/home/jarvis` (container's home)
- **Project organization**: All project files organized under `/home/jarvis/jarvis-assistant/`
- **Claude Code persistence**: Authentication and config files persist in `/home/jarvis/.claude/`
- **Development tools**: Pre-installed Node.js, Python, git, vim, and build tools
- **SSH & AWS**: Your SSH keys and AWS credentials mounted for git/cloud operations
- **Docker-in-Docker**: Access to Docker daemon for container management
- **Terminal colors**: Full color support with proper environment variables
- **Network access**: Standard Docker networking with internet connectivity

## Prerequisites
- Docker Desktop installed and running on your Mac
- Your Jarvis directory at `~/Documents/jarvis`

## Environment Variables

### Setting up Environment Variables
1. Copy the example environment file:
   ```bash
   cp jarvis.env.example jarvis.env
   ```

2. Edit `jarvis.env` with your actual values:
   ```bash
   vim jarvis.env
   # or
   nano jarvis.env
   ```

3. The `jarvis.env` file will be automatically loaded when starting the container

### How it Works
- Environment variables are loaded from `jarvis.env` using Docker Compose's `env_file` directive
- Variables from `jarvis.env` are loaded first
- Built-in environment variables (USER, HOME, TERM, etc.) will override any conflicting values from `jarvis.env`
- The `jarvis.env` file is ignored by git to keep sensitive data secure

### Example jarvis.env
```bash
# API Keys
OPENAI_API_KEY=sk-your_openai_key
ANTHROPIC_API_KEY=sk-ant-your_anthropic_key

# Database
DATABASE_URL=postgresql://user:password@localhost:5432/jarvis

# Application Settings
DEBUG=true
LOG_LEVEL=info
```

## Troubleshooting
- If Docker build fails, ensure Docker Desktop is running
- For permission issues, the container runs as user 'jarvis' with sudo access
- SSH keys are mounted read-only from your host `~/.ssh` directory
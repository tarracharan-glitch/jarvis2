# Docker Setup for Jarvis (Optional)

> ⚠️ **Note**: Docker is an **optional alternative** to native execution. Most users should use native execution for better performance. See main [SETUP.md](../../SETUP.md) for native installation.

## Overview

This directory contains Docker configuration for running Jarvis in an isolated, containerized environment. Docker provides a consistent, reproducible environment but comes with performance overhead.

## When to Use Docker

**Consider Docker if you:**
- Need consistent environment across multiple machines
- Want complete isolation from your host system
- Are setting up CI/CD pipelines
- Need to test in a clean environment
- Have tool version conflicts on your host

**Use native execution if you:**
- Want fastest performance (no container overhead)
- Prefer direct file system access
- Want simpler debugging
- Are comfortable managing tool versions on your host

## Quick Start

### Prerequisites
- Docker Desktop installed and running
- Your jarvis-assistant directory cloned to your machine

### Launch Jarvis in Docker

From the `jarvis-assistant` directory:

```bash
# First time setup: build the container
cd docker
./start-jarvis.sh --build

# Subsequent runs: just start Jarvis
./start-jarvis.sh
```

**Options:**
- `--term` - Launch bash terminal instead of Claude Code
- `--build` - Force rebuild the container
- `--recreate` - Recreate container from scratch
- `--yolo` - Skip Claude Code permission checks

### Examples

```bash
# Interactive bash terminal
./start-jarvis.sh --term

# Force rebuild and start
./start-jarvis.sh --build

# Quick start with YOLO mode
./start-jarvis.sh --yolo
```

## Container Architecture

### What's Included

**Development Tools:**
- Git, vim, nano, curl, wget, jq, zip, build-essential

**Language Runtimes:**
- Node.js 20.x (LTS)
- Python 3.10+
- Java 21 (Temurin)
- Deno

**Build Tools:**
- Maven
- npm
- uv (Python package manager)

**Cloud & DevOps:**
- AWS CLI v2
- Google Cloud SDK (gcloud)
- Terraform
- GitHub CLI (gh)
- Temporal CLI
- Docker (Docker-in-Docker)

**AI & Testing:**
- Claude Code CLI
- Playwright + Chromium
- MCP servers (@notionhq/notion-mcp-server)

**Utilities:**
- yq (YAML processor)
- jq (JSON processor)

### Volume Mounts

The container mounts these from your host:

```
Host                              → Container
─────────────────────────────────────────────────────────
./jarvis-assistant/               → /home/jarvis/jarvis-assistant/
~/.ssh/                           → /home/jarvis/.ssh/ (read-only)
~/.aws/                           → /home/jarvis/.aws/
~/.config/gcloud/                 → /home/jarvis/.config/gcloud/
~/.gitconfig                      → /home/jarvis/.gitconfig (read-only)
~/.m2/                            → /home/jarvis/.m2/ (Maven cache)
~/.terraform.d/                   → /home/jarvis/.terraform.d/
/var/run/docker.sock              → /var/run/docker.sock (Docker-in-Docker)
```

**What this means:**
- Changes in `/home/jarvis/jarvis-assistant/` persist on your host
- Your SSH keys, AWS creds, and git config are accessible
- Maven and Terraform caches are preserved
- You can run Docker commands inside the container

### Environment Configuration

1. **Copy the environment template:**
   ```bash
   cp jarvis.env.example jarvis.env
   ```

2. **Edit with your values:**
   ```bash
   vim jarvis.env
   ```

3. **Example configuration:**
   ```bash
   # API Keys
   ANTHROPIC_API_KEY=sk-ant-your_key_here

   # Database
   MONGODB_URI=mongodb://localhost:27017/jarvis

   # Application Settings
   DEBUG=true
   LOG_LEVEL=info
   ```

**Note**: `jarvis.env` is gitignored and never committed.

## Container Management

### Building

```bash
# Initial build
docker-compose build

# Force rebuild with cache busting
docker-compose build --build-arg CACHEBUST=$(date +%s)

# Using the helper script
./start-jarvis.sh --build
```

### Running

```bash
# Start with Claude Code
./start-jarvis.sh

# Start with bash terminal
./start-jarvis.sh --term

# Multiple instances (each gets unique name)
./start-jarvis.sh  # Creates jarvis-assistant-<random-id>
```

### Stopping

```bash
# Just exit from inside the container
exit

# Or from host (kills all instances)
docker compose down
```

### Rebuilding After Changes

If you modify `Dockerfile`:
```bash
./start-jarvis.sh --build --recreate
```

## Tool Installation in Docker

**Important**: Tools installed during a session don't persist between container restarts.

### Adding Persistent Tools

To add tools that persist:

1. **Edit `Dockerfile`** (add your tool installation)
2. **Rebuild the container**:
   ```bash
   ./start-jarvis.sh --build
   ```

**Example**: Adding `htop`
```dockerfile
# Add to Dockerfile after other apt packages
RUN apt-get update && apt-get install -y htop && rm -rf /var/lib/apt/lists/*
```

### Temporary Tools (Session Only)

For one-time use:
```bash
# Inside container
sudo apt-get update && sudo apt-get install -y htop
```

This won't persist after container restart.

## Troubleshooting

### Docker Not Running
```
❌ Docker is not running. Please start Docker Desktop first.
```
**Solution**: Start Docker Desktop before running `./start-jarvis.sh`

### Permission Denied on Docker Socket
```bash
# Fix inside container
sudo chmod 666 /var/run/docker.sock
```

### Container Build Fails
```bash
# Clean rebuild
docker compose down
docker system prune -a
./start-jarvis.sh --build
```

### Port Conflicts
If you need to expose ports, edit `docker-compose.yml`:
```yaml
ports:
  - "3000:3000"  # Your app
  - "8080:8080"  # Another service
```

### Out of Disk Space
```bash
# Clean up Docker resources
docker system prune -a --volumes
```

### SSH Key Issues
Ensure your SSH keys are in `~/.ssh/` on the host and have correct permissions:
```bash
chmod 600 ~/.ssh/id_rsa
chmod 644 ~/.ssh/id_rsa.pub
```

## Performance Considerations

**Docker adds overhead:**
- Container startup time: ~2-5 seconds
- File I/O is slower (especially on macOS)
- Resource isolation uses CPU/memory

**For best performance:**
- Use native execution (see main [SETUP.md](../../SETUP.md))
- If using Docker, avoid heavy file operations
- Keep frequently accessed files in mounted volumes

## Advanced Usage

### Parallel Instances

Run multiple Jarvis instances simultaneously:
```bash
# Terminal 1
./start-jarvis.sh

# Terminal 2
./start-jarvis.sh

# Each gets unique container name: jarvis-assistant-<random-id>
```

### Custom Docker Compose

Create your own compose file:
```yaml
# docker-compose.override.yml
services:
  jarvis:
    ports:
      - "8888:8888"  # Custom port
    environment:
      - CUSTOM_VAR=value
```

### Debugging Container

```bash
# Start bash shell
./start-jarvis.sh --term

# Check installed tools
which node python3 java mvn terraform gh

# Check environment
env | grep -i jarvis
```

## Migration from Docker to Native

If you want to switch to native execution:

1. **Exit Docker container**: `exit`
2. **Run native setup** (from host):
   ```bash
   cd jarvis-assistant
   ./setup-native-macos.sh
   ```
3. **Start using native execution**:
   ```bash
   claude
   ```

Your work persists because the jarvis-assistant directory is mounted from host!

## Files in This Directory

```
docker/
├── README.md              # This file
├── DOCKER_SETUP.md        # Original Docker setup guide (legacy)
├── Dockerfile             # Container image definition
├── docker-compose.yml     # Docker Compose configuration
├── start-jarvis.sh        # Launch script
├── jarvis.env.example     # Environment variable template
└── jarvis.env             # Your environment (gitignored)
```

## Getting Help

- **Main setup guide**: [SETUP.md](../../SETUP.md)
- **Core principles**: [CLAUDE.md](../../CLAUDE.md)
- **Docker issues**: Check troubleshooting section above
- **Claude Code help**: Type `/help` inside Jarvis

---

**Remember**: Docker is optional. For best performance, use native execution!

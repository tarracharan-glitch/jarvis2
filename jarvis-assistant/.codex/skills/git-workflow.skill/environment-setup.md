# Environment Setup for Worktrees

## Automated Setup via Hooks (Recommended)

Each repository can have a `post-checkout` hook that automatically sets up the environment.

### Hook Location
```
<repo>/.git/hooks/post-checkout
```

### When It Runs
- On `git worktree add`
- On `git checkout` (branch switch)
- Only executes on branch checkout (flag `$3 == 1`)

### What It Does
1. Finds main worktree location
2. Copies `.env` (and `.env.local` for frontend)
3. Runs appropriate setup command

### Per-Repository Setup

| Repository | Files Copied | Setup Command |
|------------|--------------|---------------|
| **Backend** | `.env` | `./mvnw clean install -DskipTests` |
| **Python-Backend** | `.env` | `poetry install --no-interaction` |
| **Frontend** | `.env`, `.env.local` | `npm install` |

### Hook Requirements
- Must be executable: `chmod +x .git/hooks/post-checkout`
- Not tracked in git (`.git/hooks/` is local)
- Must be set up in each clone/worktree

**After worktree creation with hooks**:
- Python: Just `source .venv/bin/activate`
- Node/Java: Ready to use immediately

---

## Manual Setup (Without Hooks)

### Python
```bash
cd repos/python-backend-cb-1234
cp ../python-backend/.env .env
python -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
# Or: poetry install
```

### Node.js
```bash
cd repos/frontend-cb-1234
cp ../frontend/.env .env
cp ../frontend/.env.local .env.local
npm install
```

### Java
```bash
cd repos/backend-cb-1234
cp ../backend/.env .env
./mvnw clean install -DskipTests
```

**Why**: Different branches may have different dependencies.

---

## Configuration Files

**Always copy config to new worktrees:**

| File | Purpose |
|------|---------|
| `.env` | Environment variables |
| `.env.local` | Local overrides (frontend) |
| Local config files | Service-specific settings |
| Test fixtures | If not in git |

---

## Docker Port Conflicts

**Risk**: Multiple worktrees running Docker may clash.

**Solution**: Use unique ports per worktree
```bash
# Worktree 1
docker run -p 8000:8000 app

# Worktree 2
docker run -p 8001:8000 app
```

---

## IDE Configuration

**Problem**: IDE may index all worktrees separately.

**Solutions**:
- Open each worktree in separate IDE window
- VSCode: Exclude other worktrees:
  ```json
  {
    "files.exclude": {
      "../*-cb-*": true,
      "../*-hotfix": true
    }
  }
  ```

---

## Database Connections

- **Local DBs**: Consider separate instances/schemas per worktree
- **Shared DBs**: Be aware multiple worktrees may write simultaneously

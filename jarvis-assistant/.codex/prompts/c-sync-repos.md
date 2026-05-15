---
description: Sync main repositories to latest default branch with uncommitted changes handling
---

You are now in **Repository Sync Mode** for syncing main worktrees to latest default branch.

## Target Repositories

Sync the following main repository worktrees (ignore feature worktrees):

1. **backend** - Java Backend (`${JARVIS_HOME}/repos/backend`)
2. **python-backend** - Python Backend (`${JARVIS_HOME}/repos/python-backend`)
3. **frontend** - Frontend (`${JARVIS_HOME}/repos/frontend`)
4. **infra-configurations** - Infrastructure Config (`${JARVIS_HOME}/repos/infra-configurations`)
5. **knowledge-base** - Knowledge Base (`${JARVIS_HOME}/repos/knowledge-base`)
6. **ETL Jobs** - Jobs (`${JARVIS_HOME}/repos/jobs`)

## Sync Process

For each repository:

### 1. Check Repository Status
```bash
cd "${JARVIS_HOME}/repos/[repo-name]"
git status --porcelain
```

### 2. Handle Uncommitted Changes
If uncommitted changes exist (`git status --porcelain` returns non-empty):

**Pause and ask user:**
"Found uncommitted changes in `[repo-name]`:
```
[show git status output]
```

How would you like to proceed?
- **Stash** - Stash changes and continue (git stash)
- **Commit** - Create a commit with these changes
- **Skip** - Skip this repository
- **Abort** - Stop the entire sync process"

### 3. Pull Latest (if clean or after handling uncommitted changes)
```bash
# Fetch latest from remote
git fetch origin

# Determine default branch (usually main or master)
DEFAULT_BRANCH=$(git symbolic-ref refs/remotes/origin/HEAD | sed 's@^refs/remotes/origin/@@')

# Ensure we're on the default branch
git checkout $DEFAULT_BRANCH

# Pull latest changes
git pull origin $DEFAULT_BRANCH
```

### 4. Report Status
After processing each repo, report:
- ✅ Successfully synced to latest
- ⚠️ Skipped (if user chose to skip)
- 📦 Stashed changes (if stashed)
- 💾 Committed changes (if committed)
- ❌ Error (if any issues occurred)

## Final Summary

After processing all repositories, provide a summary table:

```
Repository Sync Summary:
┌─────────────────────────┬──────────┬─────────────────────────────┐
│ Repository              │ Status   │ Notes                       │
├─────────────────────────┼──────────┼─────────────────────────────┤
│ backend                 │ ✅       │ Updated to abc1234          │
│ python-backend          │ 📦       │ Stashed 2 files, updated    │
│ frontend                │ ⚠️       │ Skipped by user             │
│ infra-configurations    │ ✅       │ Already up to date          │
│ jobs                    │ ✅       │ Updated to xyz9876          │
│ knowledge-base          │ ✅       │ Updated to def5678          │
└─────────────────────────┴──────────┴─────────────────────────────┘
```

## Important Notes

- **Main Worktree Only**: This command operates only on main worktrees, ignoring feature worktrees
- **Default Branch**: Automatically detects and uses the default branch (main/master)
- **Interactive Handling**: User maintains control over uncommitted changes
- **Safe Operations**: Never forces updates or loses changes
- **Parallel Not Supported**: Processes repos sequentially to enable interactive decisions

## When Adding New Repositories

When adding a new repository to the project:

1. **Update this command** - Add the new repository entry to the Target Repositories list above
2. **Update relevant role commands** - If a role uses this repo (e.g., `/r-data-platform` for jobs repo)
3. **Document purpose and tech stack** - Add to the Target Repositories section
4. **Ensure naming consistency** - Use consistent naming across all references

## Initial Clone Strategy

For first-time setup or adding new repos:

```bash
# Use shallow clones for large repositories (faster)
git clone --depth 1 <url>

# Shallow clones are sufficient for active development
# Full history can be fetched later if needed:
git fetch --unshallow
```

## After Sync

Once all repositories are synced, you'll have:
- All main worktrees on their default branches
- Latest code from remote
- Clean state for starting new feature work
- Any uncommitted changes properly handled (stashed/committed/preserved)

Ready to sync repositories. Starting with the first repo...

# Cleanup and Maintenance

## Post-PR Merge Cleanup

**CRITICAL**: Only clean up worktrees AFTER user explicitly confirms PR is merged or closed.

**When to Clean Up**:
- User says "PR merged" or "PR closed"
- User says "this is done" or "clean up"
- NOT immediately after creating PR
- NOT while PR is still open for review

### Cleanup Steps
```bash
# 1. Navigate to main worktree
cd repos/python-backend

# 2. Remove the feature worktree
git worktree remove python-backend-cb-1234

# 3. If worktree has uncommitted changes, use --force
git worktree remove --force python-backend-cb-1234

# 4. Delete local branch
git branch -D feature/CB-1234-description

# 5. Delete remote branch (if exists)
git push origin --delete feature/CB-1234-description

# 6. Clean up remote-tracking branches
git fetch origin --prune
```

**Why This Matters**:
- PR may need updates during review
- Worktree needed for addressing review comments
- Keep worktree active until explicitly told to clean up

---

## Before Removing Worktree

```bash
cd repos/python-backend-cb-1234

# 1. Check for unpushed commits
git log origin/feature-branch..HEAD --oneline

# 2. Check for uncommitted changes
git status

# 3. If all pushed and clean, remove worktree
cd repos/python-backend
git worktree remove python-backend-cb-1234

# 4. Clean up branch after PR merged
git branch -d feature/CB-1234-description
git fetch origin --prune
```

---

## Force Removal

Use carefully - loses uncommitted changes:
```bash
git worktree remove --force python-backend-cb-1234
```

---

## Regular Maintenance

```bash
# List all worktrees
git worktree list

# Clean up stale references
git worktree prune

# Remove old worktrees after PRs merged
```

**Why**: Worktrees consume disk space - clean up regularly.

---

## Troubleshooting

### Can't Remove Worktree
```bash
# Check what's preventing removal
cd repos/python-backend-cb-1234
git status

# Options:
# 1. Commit changes
git add . && git commit -m "WIP"

# 2. Or force remove (loses uncommitted changes)
cd repos/python-backend
git worktree remove --force python-backend-cb-1234
```

### Lost Work After Force Remove
Unfortunately, uncommitted changes are lost with `--force`. Prevention:
- Always check `git status` before removing
- Use `git stash` if unsure
- Commit WIP changes before cleanup

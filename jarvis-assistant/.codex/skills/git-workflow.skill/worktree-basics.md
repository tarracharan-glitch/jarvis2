# Git Worktree Guide

## Core Rule

**Main worktree always stays on `main` branch.** All feature work happens in separate worktrees.

---

## Decision: Where to Place Worktree

| Context                                                 | Placement                | Path Pattern                             |
| ------------------------------------------------------- | ------------------------ | ---------------------------------------- |
| Task exists or working on a task (`/kickoff:task` used) | Inside task directory    | `tasks/YYYY-MM-DD/NNN-name/repos/<repo>` |
| No task (PR review, hotfix, exploration)                | Sibling to main worktree | `repos/<repo>-<descriptor>`              |

**Simple rule**: If you ran `/kickoff:task`, put the worktree in that task's directory.

> **Always follow this rule** — task-specific worktrees go under the task directory. The metadata in `task.md` may be a placeholder or outdated. Update the metadata after creating the worktree.

---

## Task-Specific Worktrees

**When**: You have a task directory from `/kickoff:task`.

**Why**: Keeps code, notes, research, and exports together. Easy to archive or revisit.

**Command**:

```bash
cd repos/frontend
git fetch origin
git worktree add ../../tasks/2025-01-15/001-fix-bug/repos/frontend -b fix/description origin/production
```

**Structure**:

```

├── repos/
│   └── frontend/                      # Main worktree (always on main)
└── tasks/
    └── 2025-01-15/
        └── 001-fix-bug/
            ├── task.md
            ├── research.md
            └── repos/
                └── frontend/          # Task-specific worktree
```

---

## Sibling Worktrees

**When**: No task context — PR reviews, hotfixes, quick explorations.

**Why**: Fast to create, doesn't require task setup.

**Command**:

```bash
cd repos/frontend
git fetch origin
git worktree add ../frontend-hotfix -b hotfix/critical-fix origin/production
```

**Structure**:

```
repos/
├── frontend/                # Main worktree (always on main)
├── frontend-cb-1234/        # Feature work
├── frontend-hotfix/         # Urgent fix
└── frontend-pr-567/         # PR review
```

**Naming**: `{repo}-{descriptor}` (e.g., `frontend-cb-1234`, `backend-hotfix`)

---

## Common Operations

### Switching Between Worktrees

```bash
# No git checkout needed - just cd!
cd repos/frontend           # Main branch
cd repos/frontend-cb-1234   # Feature work
cd tasks/2025-01-15/001-fix-bug/repos/frontend  # Task work
```

### Sync with Base Branch

```bash
git fetch origin
git merge origin/main   # or origin/production
git push
```

### List Worktrees

```bash
git worktree list
```

### Remove Worktree and Branch

```bash
# From main worktree
cd repos/frontend
git worktree remove ../frontend-cb-1234   # or path to task worktree
git branch -d feature/CB-1234-description
```

---

## Branch Naming

| Type    | Pattern                       | Example                       |
| ------- | ----------------------------- | ----------------------------- |
| Feature | `feature/CB-NNNN-description` | `feature/CB-1234-add-auth`    |
| Bug fix | `fix/description`             | `fix/pdf-export-download`     |
| Hotfix  | `hotfix/CB-NNNN-description`  | `hotfix/CB-9999-critical-fix` |
| Docs    | `docs/CB-NNNN-description`    | `docs/CB-8888-update-guide`   |

No ticket? Use `CB-0000` or omit the ticket prefix.

---

## Key Advantages

- **No stashing** — Each worktree keeps its working state
- **No rebuild waits** — Dependencies isolated per worktree
- **Parallel work** — Review PR while developing feature
- **Fast switching** — Just `cd`, no git checkout
- **Clean context** — Each worktree completely isolated
- **Hotfix friendly** — Create hotfix without disrupting feature work

---

## When NOT to Use Worktrees

- **Quick inspection** — Use `git show` or GitHub web UI
- **Limited disk space** — Worktrees duplicate the working directory
- **Single task only** — If never doing parallel work, regular checkout is simpler

---

## Troubleshooting

### "Already checked out" Error

```
fatal: 'feature-branch' is already checked out at '...'
```

**Solution**:

```bash
git worktree list              # Find which worktree has it
git worktree remove <path>     # Remove first
```

### Stale Worktree References

```bash
# If worktree directory was manually deleted
git worktree prune

# Force remove stale entry
git worktree remove --force <path>
```

### Branch Not Tracking Remote

```bash
cd worktree-directory
git branch --set-upstream-to=origin/branch-name
```

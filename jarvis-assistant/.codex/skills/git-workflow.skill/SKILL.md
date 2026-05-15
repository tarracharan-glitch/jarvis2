---
name: git-workflow
description: Activate when user discusses git operations, branches, worktrees, commits, pull requests, PR reviews, code review comments, or when about to perform any git-related work. Provides comprehensive git workflow guidance including worktree management, commit conventions, PR creation, and review integration.
---

# Git Workflow Expertise

## Critical Rule

**Use git worktree for feature development. Main worktree always stays on `main` branch.**

---

## Required File Loading

**ALWAYS read the relevant file before performing these operations:**

### → Read `worktree-basics.md` when:

- Creating a new branch or worktree
- Starting any feature work
- User asks about worktree placement or structure
- Need to decide: sibling worktree vs task-specific worktree

### → Read `pr-workflow.md` when:

- Creating a pull request
- Working on an existing PR
- Handling review comments
- Checking PR status or CI checks
- User mentions PR review or feedback

### → Read `environment-setup.md` when:

- Just created a new worktree (need to set up env)
- Dependencies or .env issues
- User asks about hooks or automated setup

### → Read `cleanup-and-maintenance.md` when:

- PR is merged or closed
- User says "clean up", "done", or "remove worktree"
- Need to delete branches or worktrees

---

## Quick Reference

| Operation           | Command                                                                             |
| ------------------- | ----------------------------------------------------------------------------------- |
| Create worktree     | `git worktree add <path> -b feature/branch`                                         |
| List worktrees      | `git worktree list`                                                                 |
| Remove worktree     | `git worktree remove <path>`                                                        |
| Monitor PR          | `gh pr view <PR> --json statusCheckRollup`                                          |
| Acknowledge comment | `gh api repos/{owner}/{repo}/pulls/comments/{id}/reactions -X POST -f content='+1'` |

---

## Commit & PR Conventions

- **Format**: `TICKET-ID type: description` (e.g., `CB-1234 feat: add auth`)
- **Types**: feat, fix, refactor, docs, test, style, chore
- **No ticket?** Use `CB-0000`

---

## Handoff Protocol

1. Ensure all worktrees pushed
2. Document active worktrees in task metadata
3. Main worktree stays on main
4. All changes committed and pushed

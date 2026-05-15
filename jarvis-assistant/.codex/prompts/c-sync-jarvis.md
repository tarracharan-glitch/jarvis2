---
description: Interactive workflow to manage and sync Jarvis improvements to remote repository
---

# 🔄 Jarvis Repository Sync

**Starting interactive sync workflow for Jarvis improvements...**

## Step 1: Current Status Analysis

Let me check what changes are pending:

```bash
git status --porcelain
```

I'll analyze and categorize the changes:

### 📋 Change Categories

**Core Jarvis Files** (usually should be committed):
- `.claude/commands/` - Command updates and new features
- `CLAUDE.md` - Project instruction improvements
- `feature-templates/` - Development workflow templates
- Docker and infrastructure files

**User-Specific Files** (usually should be ignored):
- `journal/` - Daily personal entries
- `research/` - Research session outputs
- `debugging-sessions/` - Debug logs and analysis
- `task-*/` - Active feature development directories
- Personal configuration and auth files

**Unknown/New Files** (requires review):
- Any new directories or file patterns
- Configuration changes that might be environment-specific

## Step 2: File Review Process

I'll categorize the current changes and ask you to confirm what should be:
1. **Committed** - Added to this sync
2. **Ignored** - Added to .gitignore patterns
3. **Skipped** - Left as-is for later decision

## Step 3: Interactive Selection

For each category, I'll show you the files and ask:
- ✅ **Include**: Add to commit
- 🚫 **Ignore**: Add pattern to .gitignore
- ⏭️ **Skip**: Leave unchanged for now

## Step 4: Git Operations

Once you've made selections, I'll:
1. Update .gitignore with new ignore patterns
2. Create a feature branch from main (e.g., `sync-jarvis-DDMMYYYY`)
3. Stage the selected files
4. Create a descriptive commit message
5. Show you the commit summary for final approval
6. Commit changes to the feature branch
7. Push the feature branch to remote
8. Create a Pull Request to main with detailed description

## Step 5: Safety Checks

Before committing, I'll verify:
- No secrets, keys, or credentials in changes
- No large files or binaries
- Commit message follows project conventions
- All selected files are appropriate for repository

## Step 6: PR Creation

After pushing the feature branch, I'll:
1. Analyze all changes to create a comprehensive PR description
2. Draft PR summary with:
   - Overview of improvements
   - Categorized list of changes
   - Breaking changes (if any)
   - Testing/validation notes
3. Create PR using `gh pr create`
4. Return PR URL for your review

## Step 7: Final Process Reminders

Critical steps to complete:
- **Always create PR to main** - Never push directly to main branch
- **Remove worktree after PR creation** - Maintain clean worktree hygiene
- Use TodoWrite tool for tracking multi-step git operations
- Repository hygiene is essential for maintaining clean project structure

---

**Ready to start the sync process?**

Just confirm and I'll analyze your current git status and walk you through each category of changes for your approval.
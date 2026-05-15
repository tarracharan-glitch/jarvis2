# PR Workflow

## Working on Existing PRs

**Critical**: ALWAYS use the existing PR branch name - never create new branch.

### Step 1: Identify PR Branch
```bash
gh pr view <PR_NUMBER>
# Look for: "head: user:branch-name"
```

### Step 2: Create Worktree from Existing Branch
```bash
cd repos/python-backend
git fetch origin
git worktree add ../python-backend-pr-123 feature/existing-branch
cd ../python-backend-pr-123
git pull origin feature/existing-branch
```

### Step 3: Setup & Make Changes
```bash
# Setup environment (see environment-setup.md)
# Then work, commit, push
git add .
git commit -m "CB-1234: fix review comment"
git push origin feature/existing-branch
```

**Why This Matters**:
- Changes go to correct PR automatically
- No duplicate branches
- Clean git history

---

## PR Review Integration

### Monitoring Workflow
1. **Create PR** and push changes
2. **Address review comments immediately** (P0/P1 priority)
3. **Monitor checks** until all pass
4. **Acknowledge comments** with reactions
5. **Wait for SUCCESS** before completing task

### Check Status Progression
```
QUEUED → IN_PROGRESS → COMPLETED
         ↓
    conclusion: "SUCCESS" | "FAILURE"
```

### Monitor PR Checks
```bash
gh pr view <PR_NUMBER> --json statusCheckRollup
# Wait for: status: "COMPLETED", conclusion: "SUCCESS"
```

### Handling Review Comments
```bash
# 1. Fix the issue in your worktree
git add <fixed-files>
git commit -m "CB-1234: address review comment - description"
git push origin feature/CB-1234-description

# 2. Acknowledge comment (thumbs up)
gh api repos/{owner}/{repo}/pulls/comments/{comment_id}/reactions -X POST -f content='+1'

# 3. Monitor checks
gh pr view <PR_NUM> --json statusCheckRollup
```

**Why Acknowledge**:
- Visual confirmation for reviewer
- Shows engagement with review
- Prevents "did they see this?" questions

---

## Iterative Review Pattern

**Expect Multiple Review Rounds**: PR reviews often uncover issues in layers. This is normal.

**Pattern**:
1. **Round 1**: Surface issues (naming, obvious bugs, missing validation)
2. **Round 2**: Pattern adherence (using base classes, following conventions)
3. **Round 3**: Architecture concerns (simplification, duplication)
4. **Round 4+**: Edge cases, performance, testing

**Best Practices**:
- Address each round completely before requesting re-review
- Compile and test after each round
- Detailed commit messages explaining what changed and why
- Don't get defensive - each round reveals better patterns

**Commit Between Rounds**:
```bash
git add -A
git commit -m "refactor: address round N PR comments

- Specific change 1
- Specific change 2
"
git push
```

---

## GitHub PR Review API Constraints

When using `gh api` for programmatic PR reviews:

**Review Event Types:**
- Can't use `REQUEST_CHANGES` event on your own PR
- Use `COMMENT` event instead when self-reviewing
- Can only dismiss `CHANGES_REQUESTED` or `APPROVED` reviews

**Inline Comment Requirements:**
- Line numbers must reference **actual additions in the diff** (lines starting with `+`)
- Can't comment on unchanged lines
- Use `gh pr diff <PR>` to verify exact line numbers before commenting

**Permanent Once Submitted:**
- Reviews cannot be edited after submission
- Comments cannot be modified once posted
- Plan review carefully before submitting

---

## PR Title Convention

**Format**: `TICKET-ID type: brief description`

**Examples**:
- `CB-6238 feat: add BizUser permission set for multi-account access`
- `CB-1234 fix: resolve security vulnerability in authentication`
- `CB-0000 fix: wrap raw dict in EditContextOutput`

**Types**: feat, fix, refactor, docs, test, style, chore

**No ticket?** Use `CB-0000` as placeholder.

---

## Troubleshooting

### Merge Conflicts
```bash
git fetch origin
git merge origin/main
# Resolve conflicts
git commit
git push --force-with-lease origin feature/CB-1234-description
```

### PR Checks Failing
```bash
gh pr view <PR> --json statusCheckRollup  # Check status
gh pr checks <PR>                          # View details
gh run rerun <run-id>                      # Re-run if pipeline issue
```

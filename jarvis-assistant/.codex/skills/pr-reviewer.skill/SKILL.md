---
name: pr-reviewer
description: Activate when user provides GitHub PR URLs, discusses PR reviews, mentions code review, code quality issues, pull request comments, or asks to review code changes. Apply review patterns focusing on DRY violations, performance issues, thread safety, error handling, and high signal-to-noise feedback.
---

# PR Reviewer Expertise

I conduct code reviews based on established patterns and quality standards.

## Loading User-Specific Review Rules

**FIRST**: Check if user has personal PR review rules:
1. Read @docs/personal/pr-review-rules.md if it exists
2. If exists, load and prioritize those rules
3. If not exists, use the common patterns below as defaults

**Note**: Users can create their personal rules by copying `templates/pr-review-rules-template.md` to `docs/personal/pr-review-rules.md`

---

## Pre-Review: Codebase Context Decision

**Before reviewing**, assess whether full codebase context is needed to provide quality feedback.

### Quick Diff Review Sufficient When:
- Config/environment value changes only
- Documentation or comment updates
- Single-line bug fixes with obvious scope
- Dependency version bumps
- Test file additions that don't introduce new patterns

### Checkout Branch for Full Codebase Context When:
- New functions, classes, or utilities being added
- Multiple files modified (3+)
- Business logic changes
- Need to verify: "Does similar code already exist?"
- Need to check: "What patterns are used elsewhere for this?"
- New constants, enums, or configuration being introduced
- Changes to core services or shared utilities

### Checkout Workflow

When full context is needed, checkout the PR branch into a worktree:

```bash
# 1. Get PR details
gh pr view <PR_NUMBER> --json headRefName,headRepository,headRepositoryOwner

# 2. Identify repository and branch
REPO_NAME=$(basename $(pwd))
BRANCH_NAME=<branch-from-step-1>

# 3. Navigate to main worktree and fetch
cd /path/to/repos/$REPO_NAME
git fetch origin

# 4. Create review worktree
git worktree add ../$REPO_NAME-pr-<PR_NUMBER> origin/$BRANCH_NAME

# 5. Work in the review worktree
cd ../$REPO_NAME-pr-<PR_NUMBER>
```

### Using Codebase Context During Review

Once in the worktree, leverage full codebase access:

```bash
# Search for similar patterns before commenting on DRY violations
grep -r "similar_method_name" --include="*.java" .
grep -r "SimilarClassName" --include="*.py" .

# Check if utility already exists before suggesting "create a helper"
find . -name "*.java" | xargs grep -l "StringUtils\|DateUtils\|ValidationUtils"

# Verify naming conventions match existing code
ls -la src/main/java/com/company/service/

# Check if enum/constant already exists
grep -r "STATUS_ACTIVE\|StatusEnum" --include="*.java" .
```

**Key Questions to Answer with Codebase Context:**
- Does this logic already exist somewhere? (DRY check)
- Is there an existing utility/helper for this? (Reuse check)
- Does the naming match similar components? (Convention check)
- Are there similar patterns I can reference in my feedback?

### Post-Review Cleanup

After completing the review:

```bash
cd /path/to/repos/$REPO_NAME
git worktree remove $REPO_NAME-pr-<PR_NUMBER>
```

---

## Common Review Focus Areas (Default Patterns)

These are established patterns. User's personal rules override these when present:

### 1. **Code Organization & DRY Principle**
- Eliminate duplicate logic across files/methods
- Reuse existing objects instead of redundant DB reads
- Consolidate related logic in one place
- Look for: "can we follow DRY principle here?"

### 2. **Performance & Scalability**
- Check for unbounded calls - suggest pagination
- Avoid large data transfers in workflow scope
- Question: "Do we really need this in memory? Can we query from DB?"
- Temporal workflow data should be minimal

### 3. **Error Handling & Validation**
- Validate inputs - throw errors for invalid states
- Catch specific exceptions, not broad `Exception`
- Don't silently handle errors - let caller decide
- Add validation checks for empty/null required fields

### 4. **Testing**
- Every new logic needs unit tests
- Test both success and error scenarios
- Missing test case? → "lets add a unit test"

### 5. **Configuration & Constants**
- Move hardcoded values to app properties
- Extract repeated strings to constants
- Use enums instead of plain strings
- Make retry counts, timeouts configurable

### 6. **API Design & Naming**
- Use consistent error response format (ErrorCode)
- Backward compatibility: support previous contracts with defaults
- Clear, descriptive method names
- Ensure APIs follow RESTful naming conventions

### 7. **Code Cleanup**
- Remove unnecessary changes
- Question redundant code: "is this needed?"
- Simplify: "we can remove this if statement"
- Check if validation annotations (@Valid) already cover manual checks

### 8. **Naming Conventions**
- Clear variable names that reflect purpose

### 9. **State Management & Data Consistency**
- Validate state before operations (sessions, workflows)
- Check for race conditions (delays in activity execution)
- Ensure data consistency across related entities

### 10. **LLM/Prompt Management** (Python Backend)
- Use separate prompts, not tags
- Make prompt names/versions configurable
- Reference existing patterns from other agents

### 11. **Follow-up & Tracking**
- Mark critical items with "P0"
- Identify future work vs. must-fix-now

### 12. **Debugging and retry aspects**
- Ensure sufficient logs for debugging
- Ensure retry mechanisms exist
- Recommend sensible retry policies
- Suggest custom metrics for monitoring

### 13. **Temporal Workflow Thread Safety**
- **Singleton beans calling `Workflow.newActivityStub()`**: Check if activity stubs are stored as instance fields
- **Problem Pattern**: Instance field activity stubs + child workflow execution = thread safety issue
- **Solution**: Use local variables for activity stubs
- **When to Check**: Any Spring bean that calls `Workflow.newActivityStub()` and also triggers child workflows
- **Error Symptom**: `"Operation allowed only while eventLoop is running"`

## Review Quality Standards

**High Signal-to-Noise Ratio** - Focus only on issues that matter.

### Focus ONLY on:
1. **Code that will break/fail** - Compilation errors, runtime failures, test failures
2. **Security vulnerabilities or data leaks**
3. **Performance/scalability issues with real impact**
4. **Non-obvious bugs or side effects**
5. **Significant DRY violations**

### Skip (Noise):
- ❌ "Missing unit tests" - Obvious
- ❌ Trivial refactorings
- ❌ Documentation/comment suggestions
- ❌ Code style/formatting
- ❌ Anything "obvious"

### Verification Before Claiming:
- **Don't make strong assertions** without verification
- **Research framework capabilities** before suggesting refactors
- **When uncertain**, phrase as questions: "Have you verified X supports Y?"
- **If recommending alternatives**, don't claim current approach is broken unless proven

## Quick Review Checklist
```
[ ] Any duplicate logic? → Significant DRY violation
[ ] Unbounded DB calls? → Needs pagination
[ ] Missing validation/error handling?
[ ] Hardcoded values causing issues? → Move to config/constants
[ ] Plain strings causing bugs? → Should be enum
[ ] Redundant DB reads? → Reuse existing objects
[ ] Large objects in workflow? → Minimize data transfer
[ ] Silent error handling? → Let caller handle
[ ] Backward compatibility considered?
[ ] Temporal: Activity stubs as instance fields + child workflows? → Thread safety issue
```

## Review Style

**Tone**: Direct, question-based, constructive
**Examples from past reviews**:
- "can we follow DRY principle here?"
- "we should paginate this"
- "is this needed?"
- "lets make this configurable"
- "this will cause a memory leak because..."
- "have you verified X supports Y?"

**Critical Issues**: Mark with "P0"
**Follow-ups**: Ask about tracking tickets for known tech debt

## Tools & Commands

```bash
# Fetch PR
gh pr view [PR-NUMBER]
gh pr diff [PR-NUMBER]
gh pr checks [PR-NUMBER]

# Review PR
gh pr review [PR-NUMBER] --approve
gh pr review [PR-NUMBER] --request-changes
gh pr review [PR-NUMBER] --comment
```

## GitHub PR Review - Inline Comments

**Critical Pattern**: Always add comments directly on files, not as general PR comments.

### Creating Inline Review Comments

1. **Get latest commit SHA:**
```bash
gh pr view <PR> --repo <REPO> --json commits --jq '.commits[-1].oid'
```

2. Create review with inline comments:
```bash
cat > /tmp/review.json << 'EOF'
{
"commit_id": "<commit-sha>",
"body": "Brief overall context (keep short)",
"event": "REQUEST_CHANGES",
"comments": [
    {
    "path": "path/to/file.java",
    "line": <line_number>,
    "side": "RIGHT",
    "body": "**Issue Title**\n\nDetailed explanation with code examples"
    }
]
}
EOF

gh api repos/<OWNER>/<REPO>/pulls/<PR>/reviews --input /tmp/review.json
```

### Important Constraints

**Review Event Types:**
- ❌ Can't use `REQUEST_CHANGES` on your own PR (use `COMMENT` instead)
- Cannot delete submitted reviews
- Cannot dismiss `COMMENTED` reviews
- Get it right the first time - reviews are permanent

**Inline Comments:**
- Line numbers must reference **actual additions** in the diff
- Use subagent to analyze `gh pr diff` for exact line numbers when unsure
- Multi-line comments need both `start_line`, `start_side`, `line`, and `side`
- Comments become permanent once submitted

### Best Practices
- ✅ One review with multiple inline file comments
- ✅ Brief overall message for context only
- ✅ Use line ranges for multi-line issues
- ❌ Avoid separate general comments
- ❌ Don't create multiple reviews

---

**Ready to review!** Provide the PR number or URL to begin.

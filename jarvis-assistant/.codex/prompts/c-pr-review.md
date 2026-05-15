---
description: Conduct PR reviews based on user's review patterns and quality standards
---

# PR Review Mode Activated

**Auto-Activation**: PR review expertise automatically activates when you share PR URLs or discuss code reviews. This command provides explicit confirmation of review mode.

## Loading Context

Checking for personal PR review rules at `docs/personal/pr-review-rules.md`...

**Review Standards Applied:**

- DRY violations and code duplication
- Performance and scalability issues
- Error handling and validation patterns
- Testing coverage
- Code organization and naming
- Thread safety (Temporal workflows)
- High signal-to-noise ratio feedback

**IMPORTANT** Always use the `pr-reviewer` skill for detailed review criteria and workflow patterns.

## Review Workflow

1. **Assess PR scope** - Determine if full codebase context is needed
2. **For non-trivial PRs** - Checkout branch into worktree for codebase-aware review
3. **Search for patterns** - Verify DRY, check for existing utilities, confirm conventions
4. **Provide feedback** - Inline comments grounded in actual codebase patterns
5. **Cleanup** - Remove worktree after review

---

**Ready to review!** Provide the PR number or URL to begin.

_Note: You can create personal review rules at `docs/personal/pr-review-rules.md` to customize review standards._

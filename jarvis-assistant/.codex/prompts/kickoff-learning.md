---
description: Capture learnings, patterns, and insights for future reference
---

# Capture Learning

Document knowledge worth preserving: process improvements, bug patterns, workflow optimizations, technical insights.

## Learning Types

Ask user which type to capture:

### 1. Jarvis System Update (CLAUDE.md)

- **Location:** `/CLAUDE.md`
- **Use:** System-wide rules for all work
- **Examples:** Operating principles, memory patterns, file conventions

### 2. Codebase-Specific (repos/\*/CLAUDE.md)

- **Location:** `/repos/<repo-name>/CLAUDE.md`
- **Use:** Repo-specific patterns, architecture, conventions
- **Examples:** Build process, testing patterns, deployment steps

### 3. Workflow Update (.claude/commands/kickoff/\*)

- **Location:** `.claude/commands/kickoff/*.md`
- **Use:** Enhance existing workflows
- **Examples:** Better questions, additional steps, clarifications

### 4. General Learning (learnings/)

- **Location:** `learnings/YYYY-MM-DD_<topic>.md` or `learnings/shared/<topic>.md`
- **Use:** Standalone learnings, playbooks, references
- **Examples:** Tool usage, debugging techniques, API patterns

## Workflow

**1. Understand the Learning**

- What did we learn?
- Why is it important?
- When to apply it?
- Where does it belong?

**2. Determine Location**

- **Jarvis System:** Affects all work → `/CLAUDE.md`
- **Repo-Specific:** Only applies to one codebase → `/repos/<repo>/CLAUDE.md`
- **Workflow Enhancement:** Improves kickoff command → `.claude/commands/kickoff/*.md`
- **General Learning:** Standalone knowledge → `learnings/`

**3. Create or Update**

For CLAUDE.md updates:

- Read existing file, identify section
- Propose addition/change
- Get user approval

For workflow updates:

- Read existing prompt
- Show before/after
- Get user approval

For new learnings:

```markdown
# [YYYY-MM-DD] <Title>

<Brief description>

## Tags

<tag1>, <tag2>, <tag3>

## Related

- [[daily_YYYY-MM-DD]]
- [[other_related_file]]

## Context

<What prompted this?>

## Learning

<The actual insight>

## Application

<When and how to apply>

## Examples

<Code, commands, concrete examples>
```

**4. Store in Memory**

- Store reference with key tags
- Link to related work

## Best Practices

- Be specific with examples
- Tag appropriately for retrieval
- Link to context that prompted learning
- Keep actionable (what to do, not just what happened)
- Review before storing

## What NOT to Capture

- Obvious/well-documented info
- One-off fixes with no pattern
- Temporary workarounds
- Daily routine completions
- Context-specific details that won't generalize

$ARGUMENTS

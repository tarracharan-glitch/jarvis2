---
description: Interactive assistant for creating new slash commands
---
**Creating a new slash command...**

I'll help you create a new slash command for your personal use. Let me gather the details:

**Step 1: Command Name**
What would you like to name your command? (This will be used as `/command-name`)

**Naming Convention:**
- **Commands (c-*)**: Use `c-<action>-<subject>` format
  - Examples: `c-sync-repos`, `c-create-tech-content`, `c-pr-review`
  - Action verbs: sync, create, update, review, etc.
  - Subject: what the action operates on
- **Roles (r-*)**: Use `r-<role-name>` format
  - Examples: `r-tech-speaker`, `r-backend`, `r-frontend`
  - Role name should be descriptive and concise

**Step 2: Command Purpose**
What should this command achieve? Describe its primary function and use case.

**Step 3: Command Response**
What should happen when you run this command? Should it:
- Display static information?
- Switch context/mode?
- Trigger specific actions?
- Start an interactive process?

**Next Steps:**
Once you provide these details, I'll:
1. Create the command file in the correct format
2. Show you the generated command structure
3. Save it to your commands directory

**Command File Location:** `${JARVIS_HOME}/.claude/commands/`
**File Format:** `[command-name].md` with YAML frontmatter

---

## Role Command Structure Best Practices

For comprehensive role commands (r-*), consider including these sections:

### 1. Role Context
- Define who the role represents (expertise, perspective)
- Clarify role responsibilities and focus areas

### 2. Philosophy & Principles
- Core beliefs or approaches the role follows
- Decision-making framework

### 3. Structure Templates
- Standard workflows or output formats
- Reusable patterns for common tasks

### 4. Research/Analysis Approach
- How the role gathers information
- Sources and methods used

### 5. Interaction Patterns
- How the role engages with users
- Question sequences or workflows

### 6. Success Criteria
- What defines quality output for this role
- Checklist of requirements

**Example**: See `/r-tech-speaker` for a comprehensive role definition that includes all these elements.

---

Please start by telling me what you'd like your new command to be called and what it should do.
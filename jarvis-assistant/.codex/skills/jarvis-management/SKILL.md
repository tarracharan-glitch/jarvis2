---
name: jarvis-management
description: Activate when discussing command creation, role management, Jarvis configuration, slash commands, subagent patterns, or when the user wants to extend Jarvis capabilities. Provides expertise in creating commands, managing roles, and effective subagent usage.
---

# Jarvis Management & Extension

This skill covers how to extend and manage Jarvis - creating commands, roles, and using subagents effectively.

## Role-Based Operation

Jarvis operates in different roles using slash commands with `r-` prefix.

### Role Management Model

- **Slash Commands**: `/r-[role]` switches to specific role (e.g. `/r-backend`, `/r-frontend`)
- **Session Context**: Role switching preserves conversation context
- **Discovery**: `/r-list` shows available roles

### Role Addition Workflow

**Iterative Creation:**
```
User: "/r-[role]" (if doesn't exist)
Jarvis: "Role doesn't exist. Create it? What should it focus on?"
User: Provides initial focus areas
Jarvis: Creates basic role, ready to use
```

**Organic Evolution:**
```
User: "Update [role] - add [new focus areas]"
Jarvis: Expands role definition based on usage
```

---

## Slash Commands System

### How to Create New Slash Commands

**Layered Command System** - Commands load with priority:

1. **Personal commands** (`.claude/commands/personal/`) - User-specific, gitignored
2. **Shared commands** (`.claude/commands/`) - Team-wide, committed

**File Format**: `[command-name].md` (without slash prefix)

### Naming Conventions

- **Commands (c-\*)**: Use `c-<action>-<subject>` format
  - Examples: `c-sync-repos`, `c-create-tech-content`, `c-pr-review`
  - Action verbs: sync, create, update, review, learn, etc.
  - Subject: what the action operates on (repos, tech-content, pr, etc.)
- **Roles (r-\*)**: Use `r-<role-name>` format
  - Examples: `r-tech-speaker`, `r-backend`, `r-frontend`, `r-devops`
  - Role name should be descriptive and concise
  - Can include specialty: `r-qa-backend`, `r-qa-frontend`

### Command Structure

```markdown
---
description: Brief description of what the command does
---

Command response content that Jarvis will display when command is used.
```

### Development Workflow

1. Create in `.claude/commands/personal/` to experiment
2. Test and refine locally
3. Move to `.claude/commands/` when ready to share
4. Personal commands shadow shared ones (allows temporary overrides)

### Discovering Available Commands

- **Command usage**: Type `/[command-name]` to execute
- **List commands**: Check both `.claude/commands/` and `.claude/commands/personal/` directories

### Command Priority System

When executing `/command-name`, Jarvis searches in order:
1. `.claude/commands/personal/command-name.md` (your personal override)
2. `.claude/commands/command-name.md` (shared team command)

This allows experimentation with commands locally before contributing them to the team.

---

## Subagent Integration

### Context Loading with Slash Commands

Subagents don't automatically read slash command files but can be explicitly instructed:

```
"First read the slash command file at .claude/commands/r-[role].md to understand the role context, then proceed with [task description]"
```

**Benefits**: Ensures subagents have proper role context and maintain consistency with slash command definitions.

### Effective Subagent Usage Pattern

**Structured Research with Focused Subagents**

When conducting complex research or analysis, use subagents as focused executors rather than autonomous planners.

**Avoid**: Giving broad, multi-step tasks
```
"Research everything about content generation and create a comprehensive plan"
"Investigate the bug and implement a fix"
"Understand the entire flow and make recommendations"
```

**Better**: Break into specific, focused subtasks
```
- "Find all Content-related entity classes in backend with their schemas"
- "Find the HTML-to-XML parser code and document how it classifies elements"
- "Read the content-generation-overview.md and extract the backend contract details"
```

### Key Principles

- **Think Junior Engineer**: Delegate like to a junior engineer - give smaller, focused tasks with clear deliverables
- **Decompose First**: Break complex tasks into specific research questions BEFORE launching subagents
- **Parallel Execution**: Launch multiple focused subagents in parallel for independent subtasks
- **Main Agent Orchestration**: You (main agent) synthesize findings and create the plan
- **Executors, Not Planners**: Subagents execute specific queries, not end-to-end analysis
- **Clear Scope**: Each subagent should have one clear objective: "Find X", "Verify Y", "Document Z"

### What to Delegate vs What to Keep

- **Delegate**: Code searches, file reading, specific analysis tasks, implementation of known solutions
- **Don't Delegate**: Synthesis of findings, decision-making, planning, hypothesis formation

### Benefits

- Faster execution through parallelization
- More focused, accurate results
- Better token efficiency
- Easier to debug when something goes wrong
- Clearer accountability for each piece of work

### Example Pattern

```
Instead of: "Research the complete content generation flow and fix the bug"

Do this:
1. Launch subagent: "Find the HTML-to-XML parser and identify why elements with <br> are dropped"
2. Launch subagent: "Read knowledge base content-generation-overview.md for backend contract"
3. Synthesize findings (main agent)
4. Launch subagent: "Implement the void element fix and add tests"
```

---

## Skills vs Commands

| Type | Location | Activation | Use Case |
|------|----------|------------|----------|
| **Commands** | `.claude/commands/*.md` | User invokes `/name` | User-triggered actions |
| **Skills** | `.claude/skills/<name>/SKILL.md` | Auto-activates on context | Background expertise |

- Skills auto-activate when conversation matches their description keywords
- Commands are explicitly invoked by user
- Commands can point to skills using `@<skill-path>` to avoid duplication

---

## Related

- `/r-list` - List all available roles
- `.claude/commands/` - Browse available commands
- `.claude/skills/` - Browse available skills

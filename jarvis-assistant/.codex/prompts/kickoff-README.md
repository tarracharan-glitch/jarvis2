# Kickoff Commands for Claude Code

Jarvis workflow commands optimized for Claude Code CLI. Simple, focused task management.

Located in: `.claude/commands/kickoff/`

## Core Workflow

### /kickoff:task

**Create task structure** - Sets up minimal task folder with task.md

Creates `tasks/YYYY-MM-DD/NNN-slug/task.md` for implementation notes.

```bash
/kickoff:task "task-name"
```

## Extensions

Run these **inside** an existing task directory after `/kickoff:task`:

### /kickoff:research

**Discovery work** - Attach research notes for investigation

```bash
/kickoff:research "focus area"
```

### /kickoff:debug

**Incident investigation** - Structured debugging session

```bash
/kickoff:debug "symptom summary"
```

## Supporting Commands

### /kickoff:daily-notes

**Daily log** - Track focus, work, learnings, changelog

```bash
/kickoff:daily-notes
```

### /kickoff:learning

**Capture knowledge** - Document patterns, insights, improvements

```bash
/kickoff:learning
```

### /kickoff:meeting-notes

**Meeting capture** - Document discussions, decisions, action items

```bash
/kickoff:meeting-notes
```

### /kickoff:rca

**Root cause analysis** - Document incident with 5 Whys

```bash
/kickoff:rca
```

## File Structure

```
tasks/YYYY-MM-DD/NNN-slug/
├── meta.json          # Metadata (paths, timestamps)
├── task.md            # Main task file
├── research.md        # Optional discovery notes
├── debugging.md       # Optional incident notes
└── exports/           # Optional (logs, reports)
```

## Command Design Principles

Claude Code commands are:

- **Concise** - Action-oriented, minimal verbosity
- **Practical** - Focus on immediate tools and context
- **Structured** - Frontmatter with description for discoverability
- **Adaptive** - Agent adjusts based on context

## See Also

- `.specify/README.md` - Task system documentation
- `.codex/prompts/workflow-overview.md` - Workflow details
- `CLAUDE.md` - Jarvis system instructions

---
description: Create research notes - standalone or attach to existing task
---

# Kickoff Research - Discovery Notes

Create `research.md` for focused investigation.

## Usage Modes

### 1. Standalone Research (creates new task folder)

```bash
/kickoff:research "api architecture patterns"
```

Creates: `tasks/YYYY-MM-DD/NNN-research-api-architecture-patterns/research.md`

### 2. Attach to Existing Task

```bash
/kickoff:research "001" "database options"
```

Attaches `research.md` to task 001.

### 3. Inside Task Directory

```bash
cd tasks/YYYY-MM-DD/001-feature/
/kickoff:research "performance optimization"
```

## Script

```bash
# Standalone
./.specify/scripts/create-research.sh "topic"

# Attach to task
./.specify/scripts/create-research.sh "<task-id>" "topic"
```

## Dialogue Checklist

**Objective**

- Clarify the question or hypothesis
- Capture background context and constraints

**Exploration**

- Identify code, docs, or experiments to review
- Track findings, references, partial answers

**Open Questions**

- Record unknowns, blockers, validation needs

**Next Steps**

- Recommend follow-up actions
- Note owners or timelines if applicable

## Artifacts

- **research.md** - Populate sections above
- **Daily note** - Add high-level summary if helpful
- **Related files** - Update task.md if it exists

**IMPORTANT** Always use the `researcher` skill for complete research patterns and workflows.

$ARGUMENTS

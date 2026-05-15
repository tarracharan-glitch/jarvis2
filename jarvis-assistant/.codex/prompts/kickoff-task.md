---
description: Create task folder with minimal task.md structure
---

# Kickoff Task - Create Task Structure

Create a task folder with minimal `task.md` file for implementation notes.

## Script

```bash
./.specify/scripts/create-task.sh "<task-name>" ["Optional Title"]
```

## What it does

- Creates `tasks/YYYY-MM-DD/NNN-task-name/` folder structure
- Generates minimal `task.md` from template
- Creates `meta.json` with task metadata
- Links task in today's daily note as a **checkable item**: `- [ ] <TaskName> [[<TaskDir>]]`

## Usage

**Create new task:**

```
/kickoff:task "implement-auth"
```

**With custom title:**

```
/kickoff:task "fix-bug" "Fix Login Timeout Issue"
```

## Next Steps

- Fill in the Notes section as you work
- Suggest to use `/kickoff:research` for discovery work
- Suggest to use `/kickoff:debug` for incident investigation
- If the task is an experiment ask the user if they want to setup env for the same using @scripts/setup_environment_env.sh

---

$ARGUMENTS

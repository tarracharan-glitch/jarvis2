# Jarvis Task Management System

Simple, focused task management for getting work done quickly.

## Philosophy

**Minimal Friction** - Create structure fast, start working immediately

**Flexible Content** - task.md is minimal, you fill it as needed

**Optional Extensions** - Add research/debug only when helpful

**No Ceremony** - No phases, no complex workflows, just markdown files

---

## Workflow

```
┌─────────────────┐
│  /kickoff:task  │  ← Create Task Structure
└────────┬────────┘
         │ Creates: task.md + meta.json
         ▼
      [Work!]
         │
         │ (Optional: add extensions)
         ▼
┌─────────────────┐
│ /kickoff:research│  ← Add discovery notes (if needed)
└─────────────────┘
┌─────────────────┐
│ /kickoff:debug  │  ← Add debugging notes (if needed)
└─────────────────┘
```

---

## File Structure

Every task lives in a dated folder with a unique ID and slug:

```
tasks/YYYY-MM-DD/NNN-slug/
├── meta.json          # Metadata (file paths, timestamps, IDs)
├── task.md            # Main task file (minimal structure)
├── research.md        # Optional discovery notes
├── debugging.md       # Optional incident notes
└── exports/           # Optional (logs, test results, etc.)
```

### Example

```
tasks/2025-12-10/001-implement-auth/
├── meta.json          # {"task_id": "001", "task_slug": "implement-auth", ...}
├── task.md            # Minimal task file with Notes section
└── research.md        # Optional research notes
```

---

## Commands

### Core: /kickoff:task

**Create task structure** - Sets up minimal task folder

```bash
/kickoff:task "task-name"
```

**What it does:**
1. Creates `tasks/YYYY-MM-DD/NNN-slug/` folder
2. Generates minimal `task.md` from template
3. Creates `meta.json` with task metadata
4. Links task in today's daily note

**task.md structure:**
```markdown
# Task Title

**Created:** 2025-12-10T10:30:00Z
**Daily Note:** [[daily_2025-12-10]]

---

## Notes

<!-- Add your notes here -->

---

## Related

- [[daily_2025-12-10]]

## Tags

task, task-slug
```

### Extensions

Run these **inside** an existing task directory:

#### /kickoff:research

Attach `research.md` for discovery work

```bash
/kickoff:research "focus area"
```

#### /kickoff:debug

Attach `debugging.md` for incident investigation

```bash
/kickoff:debug "symptom summary"
```

### Supporting Commands

- `/kickoff:daily-notes` - Daily work log
- `/kickoff:learning` - Capture insights and patterns
- `/kickoff:meeting-notes` - Meeting documentation
- `/kickoff:rca` - Root cause analysis

---

## Templates & Scripts

### Templates

Located in `.specify/templates/`

**task-template.md**
- Minimal task file template
- Placeholders: `{TASK_TITLE}`, `{CREATED_AT}`, `{DAILY_NOTE_DATE}`, `{TASK_SLUG}`

**research-template.md**
- Discovery notes template
- Used by `/kickoff:research`

**debugging-template.md**
- Incident notes template
- Used by `/kickoff:debug`

**daily-note-template.md**
- Daily log template
- Used by `/kickoff:daily-notes`

### Scripts

Located in `.specify/scripts/`

**create-task.sh**
```bash
./.specify/scripts/create-task.sh "task-name" ["Optional Title"]
```
- Creates task folder and minimal task.md
- Generates unique ID and slug
- Creates meta.json
- Links to daily note
- Returns JSON with paths

**create-research.sh**
```bash
./.specify/scripts/create-research.sh "<task-slug>" "<focus>" [date]
```
- Adds research.md to existing task
- Updates meta.json
- Links to daily note

**create-debugging.sh**
```bash
./.specify/scripts/create-debugging.sh "<task-slug>" "<symptom>" [date]
```
- Adds debugging.md to existing task
- Updates meta.json
- Links to daily note

**create-daily-note.sh**
```bash
./.specify/scripts/create-daily-note.sh [date]
```
- Creates/opens daily note for today or specified date
- Carries over incomplete tasks from previous day

---

## Example Usage

### Simple Feature Implementation

```bash
# 1. Create task
/kickoff:task "add-favorite-button"

# 2. Work on implementation, adding notes to task.md as you go
# (Edit task.md with your notes, decisions, progress)

# 3. Done! That's it.
```

### Bug Investigation

```bash
# 1. Create task
/kickoff:task "fix-login-timeout"

# 2. Add debugging notes
/kickoff:debug "users logged out after 5 minutes"

# 3. Work through investigation, document in debugging.md

# 4. Document findings in task.md
```

### Feature with Research Phase

```bash
# 1. Create task
/kickoff:task "implement-websockets"

# 2. Research approaches
/kickoff:research "websocket libraries and patterns"

# 3. Document findings in research.md

# 4. Implement based on research, document in task.md
```

---

## Design Principles

### 1. Speed Over Structure

Get started immediately. Don't wait for perfect planning.

### 2. Minimal Boilerplate

task.md is intentionally minimal. Add structure only if you need it.

### 3. Flexible Documentation

Fill in as much or as little as makes sense for your task.

### 4. Date-Based Organization

Tasks organized by date for easy chronological browsing.

### 5. Optional Extensions

Research and debugging notes are optional. Add only when helpful.

### 6. No Phases

No complex workflow. Just create task and start working.

---

## Tips & Best Practices

### For Tasks

✅ **Do:**
- Start working immediately after creating task
- Use Notes section however makes sense to you
- Link to relevant files, PRs, issues
- Keep it simple

❌ **Don't:**
- Over-plan before starting
- Create excessive structure
- Wait for "perfect" documentation
- Add unnecessary complexity

### For Extensions

✅ **Use research.md when:**
- Need to investigate multiple approaches
- Exploring unfamiliar technology
- Documenting findings for future reference

✅ **Use debugging.md when:**
- Investigating production incident
- Complex bug requiring systematic debugging
- Need to document investigation steps

❌ **Skip extensions when:**
- Task is straightforward
- Don't need separate documentation
- Can document directly in task.md

---

## Migration Note

**From old SDD system:** Existing tasks with spec.md/plan.md/task.yaml will continue to work. New tasks use the simplified task.md structure. Both can coexist - no migration needed.

---

## Summary

**Simplified workflow:** `/kickoff:task` → Work → Done

**Key files:**
- `task.md` - Main task file (minimal structure)
- `meta.json` - Metadata for organization
- `research.md` - Optional discovery notes
- `debugging.md` - Optional incident notes

**Key principle:** _Get started fast. Document as you go. Keep it simple._

---

For detailed command documentation, see `.claude/commands/kickoff/README.md`

---
description: Create debugging notes - standalone or attach to existing task
---

# Kickoff Debug - Incident Investigation

Create `debugging.md` for structured incident investigation.

## Usage Modes

### 1. Standalone Debugging (creates new task folder)

```bash
/kickoff:debug "login timeout after 5 minutes"
```

Creates: `tasks/YYYY-MM-DD/NNN-debug-login-timeout/debugging.md`

### 2. Attach to Existing Task

```bash
/kickoff:debug "001" "memory leak investigation"
```

Attaches `debugging.md` to task 001.

### 3. Inside Task Directory

```bash
cd tasks/YYYY-MM-DD/001-feature/
/kickoff:debug "race condition in checkout"
```

## Script

```bash
# Standalone
./.specify/scripts/create-debugging.sh "symptom"

# Attach to task
./.specify/scripts/create-debugging.sh "<task-id>" "symptom"
```

## Dialogue Checklist

**Symptoms**

- Observed failures, logs, repro steps
- Scope of impact

**Investigation**

- Hypotheses and experiments
- Data collected (metrics, traces, commits)

**Fix/Mitigation**

- Applied mitigation or permanent fix
- Why issue remains unresolved (if applicable)

**Follow-Ups**

- Regressions to watch for
- Tickets to open, owners, timelines

## Artifacts

- **debugging.md** - Populate sections above
- **Daily note** - Summarize key outcomes
- **Related files** - Update task.md if it exists

## When to Use

- Investigating production incident
- Complex bug requiring systematic debugging
- Need to document investigation steps
- Root cause analysis for incidents

**IMPORTANT** Always use the `debug-engineer` skill for complete debugging patterns and workflows.

---

$ARGUMENTS

# 🚀 Working of Jarvis Workflows

## Overview

Simple task management focused on getting work done quickly.

## Core Workflow

### /kickoff:task - Create Task Structure

**Purpose:** Set up minimal task folder for implementation notes.

**Creates:**
- `task.md` - Main task file with minimal structure
- `meta.json` - Task metadata (ID, dates, paths)

**Process:**
1. Run script to create task folder
2. Script generates minimal task.md from template
3. Links task in daily note
4. User fills in implementation notes as they work

**Usage:**
```bash
/kickoff:task "task-name"
```

**Next:** Start working! Add research or debugging notes as needed.

---

## Extensions

These attach additional files to existing tasks:

### /kickoff:research - Discovery Notes

**Purpose:** Attach `research.md` for focused investigation.

**Requires:** Existing task with task.md

**Usage:**
```bash
/kickoff:research "focus area"
```

### /kickoff:debug - Incident Investigation

**Purpose:** Attach `debugging.md` for structured incident notes.

**Requires:** Existing task with task.md

**Usage:**
```bash
/kickoff:debug "symptom summary"
```

### /kickoff:rca - Root Cause Analysis

**Purpose:** Document incident with 5 Whys methodology.

**Usage:**
```bash
/kickoff:rca
```

---

## Supporting Commands

### /kickoff:daily-notes

**Purpose:** Track daily work, learnings, and changelog.

**Usage:**
```bash
/kickoff:daily-notes
```

### /kickoff:learning

**Purpose:** Capture patterns, insights, and improvements.

**Usage:**
```bash
/kickoff:learning
```

### /kickoff:meeting-notes

**Purpose:** Document meeting discussions and action items.

**Usage:**
```bash
/kickoff:meeting-notes
```

---

## File Structure

```
tasks/YYYYMMDD/NNN-slug/
├── meta.json          # Metadata (paths, timestamps, IDs)
├── task.md            # Main task file
├── research.md        # Optional discovery notes
├── debugging.md       # Optional incident notes
└── exports/           # Optional (logs, reports, etc.)
```

---

## Quick Start

```bash
# 1. Create task structure
/kickoff:task "implement-feature"

# 2. Add discovery notes (optional)
/kickoff:research "architecture patterns"

# 3. Add debugging notes (optional)
/kickoff:debug "login timeout issue"
```

---

## Design Principles

**Minimal friction** - Just create structure, start working

**Flexible structure** - task.md is minimal, user fills as needed

**Optional extensions** - Add research/debug only when needed

**Simple workflow** - No phases, no complex YAML, just markdown

---

$ARGUMENTS

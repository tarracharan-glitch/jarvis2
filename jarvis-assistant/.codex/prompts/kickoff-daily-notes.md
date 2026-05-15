---
description: Create or update daily note to track focus, work, learnings, and changelog
---

# Daily Notes

Manage daily work log in `notes/daily_YYYY-MM-DD.md`. When asked always create a note and then move last working day's incomplete tasks to the new note automatically.

## Script to create a daily note

```bash
./.specify/scripts/create-daily-note.sh               # today
./.specify/scripts/create-daily-note.sh 2025-10-22   # specific date
```

## Sections

- **Focus** - 1-2 bullets on today's intent
- **Work** - Task checklist with `- [ ]` / `- [x]` and links to task files
- **Learnings** - Brief takeaway → link to `learnings/YYYY-MM-DD_topic.md`
- **Change Log** - `[HH:MM] Actor action "Task"` format
  - **User** action if user asks you to do something
  - **Jarvis** action if you do something proactively
  - **System** action for automated changes

## Flow

1. Open/create today's file
2. Add tasks to Work section, link using `[[YYYY-MM-DD/NNN-task-name/task]]`
3. Log changes in Change Log
4. Automatically carry over incomplete tasks:
   - Find the most recent daily note using: `ls notes/daily-*.md | sort -r | head -5`
   - Check that note for unfinished items (unchecked `- [ ]` tasks)
   - Move to today's Work with note: "moved from [[daily_YYYY-MM-DD]]"
   - Confirm with user if carry-over looks stale

## Important Notes

- **MUST use the script** - Always use `./.specify/scripts/create-daily-note.sh` to create the daily notes
- **Never store daily notes in vector memory** - they're too verbose
- Create concise summaries in `learnings/` for important takeaways
- When user asks to add tasks, don't create task file unless explicitly requested

$ARGUMENTS

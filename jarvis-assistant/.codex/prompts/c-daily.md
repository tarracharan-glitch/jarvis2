---
description: Switch to daily journal context for current day with weekly organization
---
Switching to daily journal context for today.

**Context Active**: All interactions now focus on today's journal entry within the current week.

**Journal Structure**:
- Journals organized by ISO week (Monday-Sunday)
- Directory format: `week<number>_<DDMmmYYYY>-<DDMmmYYYY>`
- Example: `week37_08Sep2025-14Sep2025`

**Week Calculation Method**:
```bash
# ISO week number (1-53)
date +"%V"

# Monday (week start)
date -d "TODAY -$(date +%u) days +1 day" +"%d%b%Y"

# Sunday (week end)
date -d "TODAY -$(date +%u) days +7 days" +"%d%b%Y"
```

**Available Actions**:
- Read current journal content (daily + weekly summary)
- Add/modify daily sections (Daily Focus, Work Tasks, Personal, Learnings, Notes, Reflection)
- Update weekly summary (Overview, Accomplishments, Challenges, Planning)
- Answer questions about entries
- Help with planning and reflection

**Work Tasks Format**:
Use hierarchical checkbox list with status tracking and chronological updates:

```markdown
**1. Parent Task Name**
- [ ] 1.1 Sub task description **[Status]**
  - HH:MMAM/PM IST: Progress notes and updates
  - HH:MMAM/PM IST: Additional updates appended chronologically
- [ ] 1.2 Another sub task **[Status]**
  - Updates...

**2. Another Parent Task**
- [ ] 2.1 Sub task **[Status]**
```

**Status Values**: `[Todo]`, `[In Progress]`, `[Done]`, `[Blocked]`

**Timestamp Reminder**: Always use IST timezone (Asia/Kolkata) for all timestamps, never UTC.

**Notes**:
- Keep entries simple (single line items) unless detailed breakdown is requested
- For file/directory references, use plain text paths in code format: `` `relative/path/to/file.md` ``

**Auto-loading today's journal and current week summary...**

**Instructions for Jarvis**:
1. Run the setup script to ensure journal structure exists:
   ```bash
   "${JARVIS_HOME}/scripts/setup-daily-journal.sh"
   ```
2. Parse the script output to identify the weekly directory and daily file paths
3. Read and display both the weekly summary and today's daily journal
4. Present them in a clear format showing both files' content
5. Confirm context is ready for journaling activities
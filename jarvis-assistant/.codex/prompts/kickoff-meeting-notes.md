---
description: Capture meeting discussions, decisions, and action items
---

# Meeting Notes

Create: `notes/meetings/YYYY-MM-DD_meeting_title.md`

Use the helper script to create a new meeting note:

```bash
./.specify/scripts/create-meeting-note.sh "Meeting Title"            # today
./.specify/scripts/create-meeting-note.sh "Meeting Title" 20251022   # specific date
```

## Sections

- **Date & Time** - Meeting date and time
- **Attendees** - List of participants
- **📌 Agenda** - Meeting topics and objectives
- **📝 Discussion Points** - Key topics discussed (organized by topic)
- **✅ Action Items** - Tasks with checkboxes `- [ ]`, assign owners if needed
- **🔑 Key Decisions** - Important decisions made during the meeting
- **📎 Related** - Links to related tasks, documents, or previous meetings using `[[filename]]`
- **🗒️ Additional Notes** - Any other relevant information

## Flow

1. Run `create-meeting-note.sh "Meeting Title"` before or after the meeting
2. Fill in attendees and agenda
3. During/after meeting, capture discussion points organized by topic
4. Document all action items with clear owners
5. Record key decisions
6. Link to related task files or previous meeting notes
7. If action items spawn tasks, create task files and link them in Related section

## Note

- Meeting notes should be stored in `notes/meetings/` directory
- Use descriptive meeting titles (e.g., "Sprint Planning", "Architecture Review", "Client Sync")
- Link action items to task files when work items are created
- Reference meeting notes in daily notes using `[[YYYY-MM-DD_meeting_title]]`
- Meeting notes can be stored in vector memory if they contain important architectural decisions or patterns worth remembering

---

$ARGUMENTS

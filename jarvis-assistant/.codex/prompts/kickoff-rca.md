---
description: Create root cause analysis document for incident write-up
---

# Kickoff RCA - Root Cause Analysis

Document incidents with structured RCA.

## File Flow

- **If debugging session/task exists:** Add `## Root Cause Analysis` section
- **Otherwise:** Create `debugging-sessions/YYYY-MM-DD_<incident_slug>_rca.md`
- Link from daily note and related task files
- Use `Related` section for cross-links

## Template

```markdown
# <incident title>

<concise description of scope and impact>

## Tags

rca, incident, <extra_tags>

## Related

- [[daily_YYYY-MM-DD]]
- [[YYYY-MM-DD/NNN-task-name/task]]

---

## Incident Summary

- [2-3 bullets: what happened, when, who was impacted]

## Root Cause Analysis

### 5 Whys

1. Why? → <answer>
2. Why? → <answer>
3. Why? → <answer>
4. Why? → <answer>
5. Why? → <answer>

## Fix Done ✅

- <code/data/config change applied>
- <validation performed>

## Action Items 📋

| №   | Task ID | Task name | Assignee | Status | Priority |
| --- | ------- | --------- | -------- | ------ | -------- |
| 1   | <link>  | <task>    | <owner>  | <stat> | <prio>   |

## Notes 🗒️

- <additional context, experiments, references>
```

## Reminders

- Use UTC for dates/times unless local timezone required
- Attach supporting queries, logs, dashboards via links
- Create and link task files for action items immediately

---

$ARGUMENTS

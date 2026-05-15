---
name: notion
description: "Read and write Notion pages, databases, and blocks. Auto-activates for knowledge base access, documentation updates, and workspace searches."
allowed-tools:
  - Bash
  - Read
---

# Notion Knowledge Base Skill

Autonomous Notion workspace access for reading, searching, and managing pages and databases.

## When This Skill Activates

- Searching Notion workspace for information
- Reading page content or database entries
- Creating or updating documentation pages
- Managing database items (tasks, notes, records)
- Fetching knowledge base articles

## Quick Reference

All commands run via: `uv run .claude/skills/notion/scripts/notion.py <command> [options]`

| Command | Purpose | Example |
|---------|---------|---------|
| `search` | Search workspace | `search "API docs" -f page` |
| `get-page` | Get page metadata | `get-page PAGE_ID` |
| `get-content` | Get page blocks | `get-content PAGE_ID` |
| `get-database` | Get DB schema | `get-database DB_ID` |
| `get-data-source` | Get data source schema with property options | `get-data-source DS_ID` |
| `query-database` | Query DB items | `query-database DB_ID -f '{"property":"Status"...}'` |
| `create-page` | Create new page | `create-page PARENT -t "Title"` |
| `update-page` | Update page | `update-page PAGE_ID --archive` |
| `append-blocks` | Add content | `append-blocks PAGE_ID --text "..."` |
| `list-users` | List users | `list-users -l 50` |
| `get-me` | Get bot info | `get-me` |
| `parse-url` | Parse URL | `parse-url "https://notion.so/..."` |

---

## Command Details

### Search Workspace

```bash
uv run .claude/skills/notion/scripts/notion.py search "query" \
  --filter page \
  --limit 20
```

Options:
- `query` (required): Search term
- `--filter, -f`: Filter by `page` or `database`
- `--limit, -l`: Max results (default: 10, max: 100)

### Get Page Metadata

```bash
uv run .claude/skills/notion/scripts/notion.py get-page PAGE_ID_OR_URL
```

Accepts page ID or full Notion URL. Returns page properties without content.

### Get Page Content

```bash
uv run .claude/skills/notion/scripts/notion.py get-content PAGE_ID_OR_URL
```

Returns all blocks (paragraphs, headings, lists, etc.) from the page.

### Get Database Schema

```bash
uv run .claude/skills/notion/scripts/notion.py get-database DATABASE_ID_OR_URL
```

Returns database properties and schema definition.

### Query Database

```bash
uv run .claude/skills/notion/scripts/notion.py query-database DATABASE_ID \
  --filter '{"property": "Status", "select": {"equals": "Done"}}' \
  --sorts '[{"property": "Created", "direction": "descending"}]' \
  --limit 50
```

Options:
- `database_id` (required): Database ID or URL
- `--filter, -f`: Notion filter JSON
- `--sorts, -s`: Sort configuration JSON
- `--limit, -l`: Max results (default: 100)

**Filter Examples:**
```json
// Select property equals value
{"property": "Status", "select": {"equals": "In Progress"}}

// Text contains
{"property": "Name", "rich_text": {"contains": "API"}}

// Checkbox is checked
{"property": "Done", "checkbox": {"equals": true}}

// Compound filter (AND)
{"and": [
  {"property": "Status", "select": {"equals": "Active"}},
  {"property": "Priority", "select": {"equals": "High"}}
]}
```

### Create Page

```bash
# Under a page
uv run .claude/skills/notion/scripts/notion.py create-page PARENT_PAGE_ID \
  --title "New Page Title" \
  --text "Initial content paragraph"

# In a database
uv run .claude/skills/notion/scripts/notion.py create-page DATABASE_ID \
  --title "New Item" \
  --in-database \
  --properties '{"Status": {"select": {"name": "Draft"}}}'
```

Options:
- `parent_id` (required): Parent page or database ID
- `--title, -t` (required): Page title
- `--text`: Initial paragraph content
- `--properties, -p`: Properties JSON (for database items)
- `--in-database`: Flag if parent is a database

### Update Page

```bash
# Update properties
uv run .claude/skills/notion/scripts/notion.py update-page PAGE_ID \
  --properties '{"Status": {"select": {"name": "Complete"}}}'

# Archive page
uv run .claude/skills/notion/scripts/notion.py update-page PAGE_ID --archive

# Unarchive page
uv run .claude/skills/notion/scripts/notion.py update-page PAGE_ID --unarchive
```

Options:
- `page_id` (required): Page ID or URL
- `--properties, -p`: Properties JSON to update
- `--archive`: Archive the page
- `--unarchive`: Restore archived page

### Append Blocks to Page

```bash
# Add paragraph
uv run .claude/skills/notion/scripts/notion.py append-blocks PAGE_ID \
  --text "New paragraph content"

# Add heading
uv run .claude/skills/notion/scripts/notion.py append-blocks PAGE_ID \
  --text "Section Title" \
  --block-type heading_2

# Add custom blocks
uv run .claude/skills/notion/scripts/notion.py append-blocks PAGE_ID \
  --blocks '[{"type": "bulleted_list_item", "bulleted_list_item": {"rich_text": [{"text": {"content": "Item 1"}}]}}]'
```

Options:
- `page_id` (required): Page ID or URL
- `--text`: Simple text to add
- `--block-type, -b`: Block type for text (default: paragraph)
  - `paragraph`, `heading_1`, `heading_2`, `heading_3`
  - `bulleted_list_item`, `numbered_list_item`
- `--blocks`: Full blocks JSON array

### Delete Block

```bash
uv run .claude/skills/notion/scripts/notion.py delete-block BLOCK_ID
```

Archives the specified block.

### Get Block

```bash
uv run .claude/skills/notion/scripts/notion.py get-block BLOCK_ID
```

Retrieves a single block by ID.

### List Users

```bash
uv run .claude/skills/notion/scripts/notion.py list-users --limit 50
```

Returns workspace users with names and IDs.

### Get User

```bash
uv run .claude/skills/notion/scripts/notion.py get-user USER_ID
```

### Get Bot Info

```bash
uv run .claude/skills/notion/scripts/notion.py get-me
```

Returns the integration/bot user details.

### Create Comment

```bash
uv run .claude/skills/notion/scripts/notion.py create-comment PAGE_ID \
  --text "Comment text here"
```

Options:
- `page_id` (required): Page to comment on
- `--text, -t` (required): Comment content
- `--discussion-id, -d`: Reply to existing discussion

### Get Comments

```bash
uv run .claude/skills/notion/scripts/notion.py get-comments PAGE_ID --limit 50
```

### Create Database

```bash
uv run .claude/skills/notion/scripts/notion.py create-database PARENT_PAGE_ID \
  --title "Task Tracker" \
  --properties '{
    "Name": {"title": {}},
    "Status": {"select": {"options": [{"name": "Todo"}, {"name": "Done"}]}},
    "Due": {"date": {}}
  }'
```

### Update Database

```bash
uv run .claude/skills/notion/scripts/notion.py update-database DATABASE_ID \
  --title "New Title" \
  --description "Updated description"
```

### Parse Notion URL

```bash
uv run .claude/skills/notion/scripts/notion.py parse-url \
  "https://notion.so/workspace/Page-Title-abc123def456789..."
```

Output:
```json
{
  "workspace": "workspace",
  "page_id": "abc123def456789...",
  "block_id": null
}
```

---

## Environment Variables

```bash
NOTION_TOKEN    # Required: Notion integration token
```

## Integration Setup

1. Create integration at https://www.notion.so/my-integrations
2. Copy the "Internal Integration Token"
3. Add to environment: `export NOTION_TOKEN="secret_..."`
4. Share pages/databases with the integration (click ... menu > Connections > Add)

## Rate Limits

- 180 requests/minute average (3 req/sec)
- Search: 30 requests/minute

## Example Workflows

### Finding and Reading Documentation

```bash
# Search for relevant pages
uv run .claude/skills/notion/scripts/notion.py search "deployment guide" -f page

# Get page content
uv run .claude/skills/notion/scripts/notion.py get-content abc123def456...
```

### Managing Task Database

```bash
# Query active tasks
uv run .claude/skills/notion/scripts/notion.py query-database TASKS_DB_ID \
  -f '{"property": "Status", "select": {"does_not_equal": "Done"}}'

# Create new task
uv run .claude/skills/notion/scripts/notion.py create-page TASKS_DB_ID \
  --title "Review PR #123" \
  --in-database \
  --properties '{"Status": {"select": {"name": "Todo"}}, "Priority": {"select": {"name": "High"}}}'

# Mark task complete
uv run .claude/skills/notion/scripts/notion.py update-page TASK_PAGE_ID \
  --properties '{"Status": {"select": {"name": "Done"}}}'
```

### Updating Documentation

```bash
# Append new section to existing page
uv run .claude/skills/notion/scripts/notion.py append-blocks DOC_PAGE_ID \
  --text "API Changes in v2.0" \
  --block-type heading_2

uv run .claude/skills/notion/scripts/notion.py append-blocks DOC_PAGE_ID \
  --text "The following endpoints have been updated..."
```

---

## EPD Tasks Database Reference

The EPD Tasks database is the primary task tracker for the engineering team.

### IDs

| Entity | ID |
|--------|-----|
| Database ID | `7ab2acbe-7cb4-4d0c-a8cb-be324928f301` |
| Data Source ID | `4616b6cf-9b38-4a60-901b-d67262318b17` |

### Creating a Production Issue

```bash
uv run .claude/skills/notion/scripts/notion.py create-page 7ab2acbe-7cb4-4d0c-a8cb-be324928f301 \
  --title "Issue title here" \
  --in-database \
  --properties '{
    "Tags": {"multi_select": [{"name": "prod-issue"}]},
    "Components": {"multi_select": [{"name": "Content agent"}]},
    "Priority": {"select": {"name": "High"}},
    "Assignee": {"people": [{"id": "98acc8f2-9a2f-49ae-9039-185f29ed4a3d"}]}
  }'
```

**Required properties:** Tags, Components, Priority, Assignee
**Auto-set:** Function (based on Assignee)
**Leave as default:** Status, Engg Lead, and others

### Key People IDs

| Person | ID |
|--------|-----|
| Arun Kumar G | `98acc8f2-9a2f-49ae-9039-185f29ed4a3d` |

### Components (multi_select)

| Component | Color | Description |
|-----------|-------|-------------|
| Content agent | orange | Content generation, edit sessions, propagation |
| Platform backend | brown | Java backend services |
| Platform frontend | blue | Frontend/UI |
| content-edit | brown | Content editing flows |
| Campaign publish | green | Publishing workflows |
| Semantic templates | green | Template management |
| Segments | yellow | Audience segmentation |
| Journeys | purple | Customer journeys |
| Account research | red | Account/company research |
| Company context | pink | Company context management |
| IAM | red | Identity and access |

### Tags (multi_select)

| Tag | Use Case |
|-----|----------|
| prod-issue | Production bugs/incidents |

### Function (select)

| Value | Description |
|-------|-------------|
| Engg | Engineering tasks |
| Product | Product tasks |
| Design | Design tasks |

### Priority (select)

| Value | Color |
|-------|-------|
| High | red |
| Medium | yellow |
| Low | gray |

### Status (status)

| Value | Description |
|-------|-------------|
| Todo | Not started |
| In Progress | Being worked on |
| Done | Completed |

---

## Related

- **MongoDB Skill**: For database queries and analysis
- **Slack Skill**: For team communication

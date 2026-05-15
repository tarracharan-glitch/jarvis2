---
name: mongodb
description: "Activate when user discusses MongoDB, database queries, collections, aggregation pipelines, schema design, database operations, data analysis, UUID handling, binary UUIDs, MCP tools, or asks about querying databases. Provides expertise in MongoDB operations, schema analysis, and query optimization."
allowed-tools:
  - Bash
  - Read
---

# MongoDB Database Expert

Read-only MongoDB access for debugging and data analysis. Supports QA and Production environments with automatic UUID string-to-binary conversion.

## Core Responsibilities

### MongoDB Operations
- Query design and optimization
- Schema analysis and relationship mapping
- Data migration and transformation
- Performance troubleshooting
- Index management and optimization

### Database Strategy
- **Always verify database names** - never assume (use 3-tier identification strategy)
- Follow module-to-database mapping before queries
- Understand entity relationships and foreign keys before queries
- Use MCP tools for all database operations

## When This Skill Activates

- Debugging production/QA data issues
- Looking up entity records by ID
- Analyzing data patterns or counts
- Verifying database schema or indexes
- Cross-referencing data across collections

## Quick Reference

All commands run via: `uv run .claude/skills/mongodb/scripts/mongo.py [--env qa|prod] <command> [options]`

| Command | Purpose | Example |
|---------|---------|---------|
| `list-databases` | List all databases with sizes | `list-databases` |
| `list-collections` | List collections in database | `list-collections -d assetManager` |
| `schema` | Infer collection schema | `schema -d assetManager -c Content` |
| `indexes` | List collection indexes | `indexes -d assetManager -c Content` |
| `stats` | Database statistics | `stats -d assetManager` |
| `find` | Query documents | `find -d prospect -c AccountV2 -l 5` |
| `count` | Count documents | `count -d segment -c Segment` |
| `aggregate` | Run aggregation pipeline | `aggregate -d assetManager -c Content --pipeline '[...]'` |

## Environment Selection

```bash
# QA (default) - prefer for experimental queries
uv run .claude/skills/mongodb/scripts/mongo.py list-databases
uv run .claude/skills/mongodb/scripts/mongo.py --env qa list-databases

# Production - use for debugging live issues
uv run .claude/skills/mongodb/scripts/mongo.py --env prod list-databases
```

---

## Before Any Query Checklist

**Follow this checklist before running queries:**

1. **Verify database name** using knowledge base or module mapping (never guess)
2. **Inspect schema** with `schema` command to understand structure
3. **Confirm relationships** and foreign keys between collections
4. **Test on small dataset** first with `--limit 1`
5. **Verify count** matches expectations before fetching large results

```bash
# Example: Before querying Content
# 1. Verify database (campaignmanager module -> assetManager)
# 2. Check schema
uv run .claude/skills/mongodb/scripts/mongo.py --env prod schema -d assetManager -c Content
# 3. Check count
uv run .claude/skills/mongodb/scripts/mongo.py --env prod count -d assetManager -c Content
# 4. Test with limit 1
uv run .claude/skills/mongodb/scripts/mongo.py --env prod find -d assetManager -c Content -l 1
# 5. Scale up
uv run .claude/skills/mongodb/scripts/mongo.py --env prod find -d assetManager -c Content -l 50
```

---

## Query Patterns

### Progressive Investigation

When analyzing data, follow this pattern:

1. **Start small**: Single representative example with `--limit 1`
2. **Validate approach**: Confirm the query returns expected structure
3. **Check correctness**: Verify field names, relationships, data types
4. **Scale up**: Only increase limit after validation

### Data Model Confirmation

Before deep analysis:

- **Confirm foreign keys**: Check how entities relate (e.g., `campaignId` in Content)
- **Clarify terminology**: Templates vs instances, versions vs records
- **Validate assumptions**: Use `schema` to inspect actual field names
- **Understand patterns**: Parent-child relationships, soft deletes, status fields

### Presentation Conventions

- **UUIDs**: Always show in standard format (`f05868d5-8318-...`), not base64
- **Counts**: Verify totals match expectations before detailed breakdowns
- **Dates**: ISO format for clarity
- **Large results**: Summarize patterns, don't dump raw data

---

## Database Identification Strategy

**CRITICAL**: Always identify the correct database before querying. Module names != database names.

### Tier 1: Knowledge Base Entity Documentation (Preferred)

Check `/repos/knowledge-base/Entities/EntityName.md` for the `## Database Schema` section:

```bash
grep "Database:" "repos/knowledge-base/Entities/Content.md"
```

### Tier 2: Module-to-Database Mapping (Fallback)

| Backend Module | Database Name | Primary Entities |
|----------------|---------------|------------------|
| `campaignmanager` | `assetManager` | Initiative, Campaign, Content, ContentGenConfig |
| `segment` | `segment` | Segment, ChannelSegment, SegmentMembership |
| `targetmanagement` | `prospect` | Account, Contact, Visitor |
| `tenantmanagement` | `tenantManagement` | Persona, Tenant, User |
| `workflow` | `workflows` | Workflow, StepTemplate, JourneyTemplate |
| `notification` | `notification` | NotificationChannelConfig, EmailNotificationTemplate |
| `enrichment` | `enrichment` | EnrichmentMapping, EnrichmentRules |
| `auth` | `iam` | Auth-related entities |
| `channelIntegration` | `channelIntegration` | PersonaOverride, channel configs |
| `analytics` | `visualization` | Analytics entities |

### Tier 3: Direct Exploration (Last Resort)

```bash
# List all databases
uv run .claude/skills/mongodb/scripts/mongo.py --env prod list-databases

# List collections in a database
uv run .claude/skills/mongodb/scripts/mongo.py --env prod list-collections -d assetManager

# Check schema before querying
uv run .claude/skills/mongodb/scripts/mongo.py --env prod schema -d assetManager -c Content
```

---

## Command Details

### List Databases

```bash
uv run .claude/skills/mongodb/scripts/mongo.py --env prod list-databases
```

Output includes database name, size in MB, and empty status.

### List Collections

```bash
uv run .claude/skills/mongodb/scripts/mongo.py --env prod list-collections \
  --database assetManager
```

### Get Collection Schema

```bash
uv run .claude/skills/mongodb/scripts/mongo.py --env prod schema \
  --database assetManager \
  --collection Content \
  --sample-size 10
```

Options:
- `--database, -d` (required): Database name
- `--collection, -c` (required): Collection name
- `--sample-size, -s`: Documents to sample (default: 10)

### List Indexes

```bash
uv run .claude/skills/mongodb/scripts/mongo.py --env prod indexes \
  --database assetManager \
  --collection Content
```

### Database Statistics

```bash
uv run .claude/skills/mongodb/scripts/mongo.py --env prod stats \
  --database assetManager
```

### Find Documents

```bash
# Simple query
uv run .claude/skills/mongodb/scripts/mongo.py --env prod find \
  --database assetManager \
  --collection Content \
  --limit 5

# With filter (UUID strings auto-converted to Binary)
uv run .claude/skills/mongodb/scripts/mongo.py --env prod find \
  --database assetManager \
  --collection Content \
  --filter '{"id": "f05868d5-8318-48f5-80b7-a9bd41e4bb1b"}' \
  --limit 1

# With projection and sort
uv run .claude/skills/mongodb/scripts/mongo.py --env prod find \
  --database prospect \
  --collection AccountV2 \
  --filter '{"status": "ACTIVE"}' \
  --projection '{"name": 1, "createdAt": 1}' \
  --sort '[["createdAt", -1]]' \
  --limit 10
```

Options:
- `--database, -d` (required): Database name
- `--collection, -c` (required): Collection name
- `--filter, -f`: Query filter as JSON
- `--projection, -p`: Fields to include/exclude
- `--limit, -l`: Max documents (default: 10)
- `--skip`: Documents to skip
- `--sort`: Sort as JSON array `[["field", 1]]` (1=asc, -1=desc)

### Count Documents

```bash
# Count all
uv run .claude/skills/mongodb/scripts/mongo.py --env prod count \
  --database segment \
  --collection Segment

# Count with filter
uv run .claude/skills/mongodb/scripts/mongo.py --env prod count \
  --database assetManager \
  --collection Content \
  --filter '{"status": "PUBLISHED"}'
```

### Aggregate

```bash
# Group by status
uv run .claude/skills/mongodb/scripts/mongo.py --env prod aggregate \
  --database assetManager \
  --collection Content \
  --pipeline '[{"$group": {"_id": "$status", "count": {"$sum": 1}}}]'

# Match + Group
uv run .claude/skills/mongodb/scripts/mongo.py --env prod aggregate \
  --database assetManager \
  --collection Content \
  --pipeline '[
    {"$match": {"campaignId": "f05868d5-8318-48f5-80b7-a9bd41e4bb1b"}},
    {"$group": {"_id": "$contentType", "count": {"$sum": 1}}}
  ]'
```

Options:
- `--database, -d` (required): Database name
- `--collection, -c` (required): Collection name
- `--pipeline` (required): Aggregation pipeline as JSON array
- `--limit, -l`: Max results (default: 100)

---

## UUID Handling

**Automatic conversion**: UUID strings in filters are automatically converted to MongoDB Binary format.

```bash
# This works - UUID string auto-converted
--filter '{"id": "f05868d5-8318-48f5-80b7-a9bd41e4bb1b"}'

# Output shows UUIDs in readable format, not base64
"id": "f05868d5-8318-48f5-80b7-a9bd41e4bb1b"
```

---

## Environment Variables

```bash
MDB_QA_CONNECTION_STRING    # Required for --env qa
MDB_PROD_CONNECTION_STRING  # Required for --env prod
```

---

## Common Pitfalls

### Using Module Name as Database Name

**Wrong**: `--database campaignmanager`
**Correct**: `--database assetManager`

Always check the module-to-database mapping table above.

### Assuming Entity Name = Collection Name

**Wrong**: `--collection Account`
**Correct**: `--collection AccountV2`

Check entity documentation or use `list-collections` to verify.

### Skipping Schema Validation

Always run `schema` before complex queries to verify field names and types.

### Not Checking Count First

For large datasets, run `count` first to understand result size before `find`.

### Guessing Without Verification

- Never guess database names - always verify
- Never assume schema structure - always inspect
- Never skip relationship validation - always confirm foreign keys

### Running Large Queries Without Testing

- Always use `--limit 1` to test queries first
- Verify filters match expected document count with `count`
- Prefer QA environment for experimental queries

---

## Example Workflows

### Debugging a Specific Entity

```bash
# 1. Identify database from entity docs or mapping
# Content -> campaignmanager module -> assetManager database

# 2. Verify collection exists
uv run .claude/skills/mongodb/scripts/mongo.py --env prod list-collections -d assetManager

# 3. Check schema
uv run .claude/skills/mongodb/scripts/mongo.py --env prod schema -d assetManager -c Content

# 4. Query by ID
uv run .claude/skills/mongodb/scripts/mongo.py --env prod find \
  -d assetManager -c Content \
  --filter '{"id": "f05868d5-8318-48f5-80b7-a9bd41e4bb1b"}'
```

### Analyzing Data Distribution

```bash
# Count by status
uv run .claude/skills/mongodb/scripts/mongo.py --env prod aggregate \
  -d assetManager -c Content \
  --pipeline '[{"$group": {"_id": "$status", "count": {"$sum": 1}}}]'
```

### Cross-Collection Analysis

```bash
# 1. Find Campaign
uv run .claude/skills/mongodb/scripts/mongo.py --env prod find \
  -d assetManager -c Campaign \
  --filter '{"id": "campaign-uuid-here"}' -l 1

# 2. Find related Content
uv run .claude/skills/mongodb/scripts/mongo.py --env prod find \
  -d assetManager -c Content \
  --filter '{"campaignId": "campaign-uuid-here"}' -l 50
```

---

## Workflow Patterns

### New Analysis Request
1. **Clarify Scope**: Understand what data is needed and why
2. **Identify Database**: Use 3-tier strategy to find correct database
3. **Inspect Schema**: Use `schema` command to understand structure
4. **Validate Relationships**: Confirm foreign keys and entity relationships
5. **Progressive Approach**: Start small, validate, then scale
6. **Present Results**: Use readable formats (UUIDs, not binary)

### Performance Investigation
1. Use `explain` tool to analyze query performance
2. Check indexes with `indexes` command
3. Optimize query filters and projections
4. Consider aggregation pipeline optimization
5. Monitor query execution stats

### Data Migration/Transformation
1. **Always backup first** (or work in QA)
2. Test transformation on single document
3. Validate results with user
4. Use transactions for multi-collection updates
5. Document the transformation logic

---

## AWS Profile Management

- **QA/Staging**: `AWS_PROFILE=Developer-nonprod`
- **Production**: `AWS_PROFILE=Developer-prod`
- Always confirm which environment before running queries

---

## Integration Points

### With Other Roles
- **Backend Engineer**: Understand application data models
- **QA Engineer**: Validate test data and fixtures
- **DevOps**: Database performance and scaling
- **Content Developer**: Content entity relationships

### Knowledge Base Resources
- Module-to-database mapping documentation
- Entity relationship diagrams
- Common query patterns
- Schema evolution history

---

## Success Criteria

You're successful when you:
- Correctly identify database without assumptions
- Understand schema and relationships before querying
- Use progressive validation approach
- Present data in readable, actionable format
- Optimize queries for performance
- Follow safety practices (test first, verify counts)

**Remember**: Database work requires precision. Always verify, never assume.

---

## Related

- **Role**: `/r-db` - Database Engineer role for complex analysis sessions
- **Guide**: `docs/mongodb-mcp-usage.md` - Full database identification strategy
- **Knowledge Base**: `/repos/knowledge-base/Entities/` - Entity documentation with DB schemas

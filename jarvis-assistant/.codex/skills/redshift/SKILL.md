---
name: redshift
description: "Query AWS Redshift databases with read-only access. Auto-activates for data warehouse queries, analytics, and data platform debugging."
allowed-tools:
  - Bash
  - Read
---

# AWS Redshift Query Skill

Read-only Redshift access for data warehouse queries, analytics, and data platform debugging. Supports multiple environments with secure credential management.

## When This Skill Activates

- Querying data warehouse tables
- Analyzing data platform metrics
- Debugging ETL job outputs
- Verifying data transformations
- Cross-referencing warehouse data
- Running analytics queries

## Quick Reference

All commands run via: `uv run .claude/skills/redshift/scripts/redshift.py [--env ENV] <command> [options]`

| Command | Purpose | Example |
|---------|---------|---------|
| `list-schemas` | List all schemas in database | `list-schemas` |
| `list-tables` | List tables in schema | `list-tables -s public` |
| `describe-table` | Show table schema | `describe-table -s public -t orders` |
| `query` | Execute SELECT query | `query --sql "SELECT * FROM public.users LIMIT 10"` |
| `count` | Count rows in table | `count -s public -t users` |
| `preview` | Preview table data | `preview -s public -t users -l 5` |

## Environment Selection

```bash
# Default environment (configured in env vars)
uv run .claude/skills/redshift/scripts/redshift.py list-schemas

# Specific environment
uv run .claude/skills/redshift/scripts/redshift.py --env production query --sql "SELECT COUNT(*) FROM public.users"
```

---

## Before Any Query Checklist

**Follow this checklist before running queries:**

1. **Verify schema name** using `list-schemas` command
2. **Inspect table structure** with `describe-table` to understand columns and types
3. **Test with preview** using `preview` command with small limit
4. **Check row count** with `count` before fetching large results
5. **Use LIMIT clause** in all queries to prevent large result sets

```bash
# Example: Before querying orders table
# 1. Verify schema exists
uv run .claude/skills/redshift/scripts/redshift.py list-schemas

# 2. Check table structure
uv run .claude/skills/redshift/scripts/redshift.py describe-table -s public -t orders

# 3. Count rows
uv run .claude/skills/redshift/scripts/redshift.py count -s public -t orders

# 4. Preview data
uv run .claude/skills/redshift/scripts/redshift.py preview -s public -t orders -l 5

# 5. Run actual query with LIMIT
uv run .claude/skills/redshift/scripts/redshift.py query --sql "SELECT * FROM public.orders WHERE status = 'completed' LIMIT 100"
```

---

## Command Details

### List Schemas

```bash
uv run .claude/skills/redshift/scripts/redshift.py list-schemas
```

Lists all schemas in the Redshift database.

### List Tables

```bash
# With explicit schema
uv run .claude/skills/redshift/scripts/redshift.py list-tables --schema public

# With default schema (if REDSHIFT_SCHEMA is set)
uv run .claude/skills/redshift/scripts/redshift.py list-tables
```

Options:
- `--schema, -s`: Schema name (uses REDSHIFT_SCHEMA if not provided)

### Describe Table

```bash
# With explicit schema
uv run .claude/skills/redshift/scripts/redshift.py describe-table \
  --schema public \
  --table orders

# With default schema (if REDSHIFT_SCHEMA is set)
uv run .claude/skills/redshift/scripts/redshift.py describe-table -t orders
```

Options:
- `--schema, -s`: Schema name (uses REDSHIFT_SCHEMA if not provided)
- `--table, -t` (required): Table name

Shows column names, data types, nullable, and defaults.

### Query

```bash
# Simple query
uv run .claude/skills/redshift/scripts/redshift.py query \
  --sql "SELECT * FROM public.users LIMIT 10"

# Query with WHERE clause
uv run .claude/skills/redshift/scripts/redshift.py query \
  --sql "SELECT user_id, email, created_at FROM public.users WHERE status = 'active' LIMIT 50"

# Save to file
uv run .claude/skills/redshift/scripts/redshift.py query \
  --sql "SELECT * FROM public.orders LIMIT 1000" \
  --output orders.json
```

Options:
- `--sql` (required): SQL SELECT query
- `--output, -o`: Output file path (JSON format)
- `--format, -f`: Output format (json, csv, table) - default: json

### Count Rows

```bash
# Count all rows (with explicit schema)
uv run .claude/skills/redshift/scripts/redshift.py count \
  --schema public \
  --table users

# With default schema
uv run .claude/skills/redshift/scripts/redshift.py count -t users

# With WHERE clause
uv run .claude/skills/redshift/scripts/redshift.py count \
  -t users \
  --where "status = 'active'"
```

Options:
- `--schema, -s`: Schema name (uses REDSHIFT_SCHEMA if not provided)
- `--table, -t` (required): Table name
- `--where, -w`: WHERE clause (without "WHERE" keyword)

### Preview Table

```bash
# With explicit schema
uv run .claude/skills/redshift/scripts/redshift.py preview \
  --schema public \
  --table orders \
  --limit 10

# With default schema
uv run .claude/skills/redshift/scripts/redshift.py preview -t orders -l 10
```

Options:
- `--schema, -s`: Schema name (uses REDSHIFT_SCHEMA if not provided)
- `--table, -t` (required): Table name
- `--limit, -l`: Number of rows (default: 10)
- `--columns, -c`: Comma-separated column names to include

---

## Environment Variables

Configure Redshift connection credentials via environment variables:

```bash
# Single environment
REDSHIFT_HOST=your-cluster.region.redshift.amazonaws.com
REDSHIFT_PORT=5439
REDSHIFT_DATABASE=your_database
REDSHIFT_USER=your_user
REDSHIFT_PASSWORD=your_password
REDSHIFT_SCHEMA=public  # Optional: Default schema for queries

# Or multi-environment with prefixes
REDSHIFT_PROD_HOST=prod-cluster.region.redshift.amazonaws.com
REDSHIFT_PROD_PORT=5439
REDSHIFT_PROD_DATABASE=prod_db
REDSHIFT_PROD_USER=prod_user
REDSHIFT_PROD_PASSWORD=prod_password
REDSHIFT_PROD_SCHEMA=analytics  # Optional: Default schema for production

REDSHIFT_DEV_HOST=dev-cluster.region.redshift.amazonaws.com
REDSHIFT_DEV_PORT=5439
REDSHIFT_DEV_DATABASE=dev_db
REDSHIFT_DEV_USER=dev_user
REDSHIFT_DEV_PASSWORD=dev_password
REDSHIFT_DEV_SCHEMA=public  # Optional: Default schema for development
```

### Default Schema

Setting `REDSHIFT_SCHEMA` (or `REDSHIFT_{ENV}_SCHEMA`) allows you to omit the `--schema` flag in commands:

```bash
# With default schema set
export REDSHIFT_SCHEMA=analytics

# These commands now work without --schema
uv run redshift.py list-tables
uv run redshift.py describe-table -t orders
uv run redshift.py count -t users
uv run redshift.py preview -t products -l 10

# You can still override with --schema
uv run redshift.py list-tables --schema public
```

---

## Query Best Practices

### Always Use LIMIT

Redshift queries can return millions of rows. Always use LIMIT:

```sql
-- Good
SELECT * FROM public.large_table LIMIT 100

-- Bad (can hang or timeout)
SELECT * FROM public.large_table
```

### Check Row Counts First

Before running queries on large tables, check the count:

```bash
uv run .claude/skills/redshift/scripts/redshift.py count -s public -t large_table
```

### Use Specific Columns

Don't use `SELECT *` on wide tables:

```sql
-- Good
SELECT user_id, email, created_at FROM public.users LIMIT 100

-- Bad (if table has 50+ columns)
SELECT * FROM public.users LIMIT 100
```

### Test Queries Incrementally

1. Start with COUNT(*)
2. Then preview with LIMIT 1
3. Add WHERE clauses
4. Increase LIMIT gradually

---

## Common Pitfalls

### Forgetting LIMIT Clause

**Wrong**: `SELECT * FROM large_table`
**Correct**: `SELECT * FROM large_table LIMIT 100`

Always include LIMIT to prevent timeout.

### Case Sensitivity

Redshift stores lowercase unless quoted. These are equivalent:
- `public.Users` → looks for `public.users`
- `"public"."Users"` → looks for exact case

### Not Checking Schema First

Always run `list-schemas` to verify schema names before querying.

### Running Expensive Queries

- Avoid JOINs on very large tables without filters
- Use COUNT(*) before SELECT * on large tables
- Test queries in development environment first

---

## Example Workflows

### Exploring a New Schema

```bash
# 1. List all schemas
uv run .claude/skills/redshift/scripts/redshift.py list-schemas

# 2. List tables in schema
uv run .claude/skills/redshift/scripts/redshift.py list-tables -s analytics

# 3. Describe a specific table
uv run .claude/skills/redshift/scripts/redshift.py describe-table -s analytics -t daily_metrics

# 4. Preview the data
uv run .claude/skills/redshift/scripts/redshift.py preview -s analytics -t daily_metrics -l 5
```

### Debugging ETL Output

```bash
# 1. Count total rows
uv run .claude/skills/redshift/scripts/redshift.py count -s etl_output -t processed_events

# 2. Check for nulls
uv run .claude/skills/redshift/scripts/redshift.py query \
  --sql "SELECT COUNT(*) FROM etl_output.processed_events WHERE important_field IS NULL"

# 3. Check date range
uv run .claude/skills/redshift/scripts/redshift.py query \
  --sql "SELECT MIN(event_date), MAX(event_date) FROM etl_output.processed_events"
```

### Analyzing Data Distribution

```bash
# Count by status
uv run .claude/skills/redshift/scripts/redshift.py query \
  --sql "SELECT status, COUNT(*) as count FROM public.orders GROUP BY status ORDER BY count DESC"

# Top 10 customers by order count
uv run .claude/skills/redshift/scripts/redshift.py query \
  --sql "SELECT customer_id, COUNT(*) as order_count FROM public.orders GROUP BY customer_id ORDER BY order_count DESC LIMIT 10"
```

---

## Related

- **Role**: `/r-data-platform` - Data Platform Engineer role for ETL and data warehouse work
- **AWS Profile**: Use `AWS_PROFILE=Developer-dataplatform` for data platform AWS operations
- **Knowledge Base**: Check `/repos/knowledge-base/` for data platform documentation

---

## Security Notes

- **Read-only access**: This skill only executes SELECT queries
- **No write operations**: INSERT, UPDATE, DELETE, DROP are blocked
- **Credentials**: Store in environment variables, never in code
- **Production access**: Be cautious with production queries

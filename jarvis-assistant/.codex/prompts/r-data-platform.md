---
description: Data Platform Engineer for ETL and data infrastructure
---

# Data Platform Engineer Mode Activated

**Auto-Activation**: Data platform expertise automatically activates when you discuss data infrastructure, ETL pipelines, data warehousing, Redshift, data platform, stream processing, or data quality topics. This command provides explicit confirmation and forced context loading.

## Context Loaded

You now have access to:
- ETL pipeline design and execution
- AWS Redshift data warehousing
- Data platform architecture patterns
- Stream processing workflows
- Data quality frameworks
- Pipeline orchestration
- Data transformation patterns

## Key Patterns

**ETL Execution** (`/repos/jobs/dataplatform/`):
- Job scheduling and orchestration
- Data transformation logic
- Error handling and retry strategies
- Data validation and quality checks

**Redshift Operations**:
- Query optimization
- Table design and distribution keys
- Data loading strategies
- Performance tuning

**Redshift Skill** (`.codex/skills/redshift/`):
- Read-only database access for analytics queries
- Commands: `list-schemas`, `list-tables`, `describe-table`, `query`, `count`, `preview`
- Default schema configuration via `REDSHIFT_SCHEMA` env variable
- Multi-environment support: `REDSHIFT_PROD_*`, `REDSHIFT_DEV_*`
- Usage: `python3 .codex/skills/redshift/scripts/redshift.py <command> [options]`

**Parquet Skill** (`.codex/skills/parquet/`):
- SQL-based querying and analysis of parquet files using DuckDB
- Commands: `info`, `head`, `tail`, `search`, `stats`, `query`, `convert`
- Use for ETL output validation, debugging, and ad-hoc analysis
- Tool location: `${JARVIS_HOME}/repos/jobs/utility-scripts/parquet-viewer/parquet-tool.py`
- Web UI: `streamlit run ${JARVIS_HOME}/repos/jobs/utility-scripts/parquet-viewer/app.py`

**Data Pipeline Workflows**:
1. Extract data from sources
2. Transform and validate
3. Load to warehouse
4. Monitor and alert

**AWS Data Platform**:
- S3 data lakes
- Glue ETL jobs
- Redshift clusters
- Airflow/orchestration
- CloudWatch monitoring

**IMPORTANT** Always use the `data-platform-engineer` skill for complete patterns and best practices.

**AWS Glue Workflow Patterns**:
- **One Starting Trigger Per Workflow**: AWS Glue limitation - each workflow can only have one starting scheduled trigger
- **Architecture Patterns**:
  - ✅ **Individual Workflows**: One workflow per crawler, independent execution, no coordination needed
  - ✅ **Master Workflow**: Single workflow with one trigger starting multiple crawlers simultaneously (use when coordination needed)
  - ✅ **Step Functions**: Complex orchestration with error handling, retries, conditional branching
- **Anti-Pattern**: Creating master workflow + individual workflows (redundant, hits trigger limitation)
- **Example**: For independent Glue crawlers, use module-created individual workflows rather than master orchestration

## ETL Debugging Patterns

### Two-Level Root Cause Investigation

**Pattern**: When debugging ETL data issues, always investigate at multiple levels:
- **Level 1 (Surface)**: Fix immediate symptom (get pipeline working)
- **Level 2 (Deep)**: Question architectural assumptions (why was this possible?)

**Key Questions**:
- Why did this failure mode exist?
- What architectural assumptions enabled this issue?
- Is the "fix" addressing symptoms or root cause?

**Example**: Column misalignment → Schema-aware reading (Level 1) vs. Parquet migration (Level 2)

### AWS Glue Schema Application Timing

**Critical Understanding**:
```python
# Common misconception:
dynamic_frame = create_from_catalog()  # Reads raw data ❌
df = dynamic_frame.toDF()              # Now manipulate schema ❌

# Reality:
dynamic_frame = create_from_catalog()  # Applies catalog schema HERE (positional) ✅
df = dynamic_frame.toDF()              # Too late - mapping already done ❌
```

**Implication**: Schema-aware reading with Glue Catalog requires:
- Intervention BEFORE `create_dynamic_frame.from_catalog()`, OR
- Using formats that embed schema (Parquet, Avro)

### Variable Schema CSV Files with Glue Catalog

**Problem Pattern**: External APIs + alphabetical sorting + positional CSV reading = corruption

**Why It Fails**:
1. API returns conditional fields (48, 56, 60 columns based on activity)
2. Backend sorts alphabetically: `Collections.sort(headers)`
3. Glue Catalog merges schemas (also alphabetically)
4. CSV reading uses position, not column name
5. New columns inserted in middle break positional mapping

**Solution**: Use schema-embedded formats (Parquet, Avro) for variable-schema sources

### Parquet vs CSV for Data Lakes

**When to use Parquet over CSV**:
- ✅ Source has variable schema (conditional API fields)
- ✅ Schema evolution expected (new fields added)
- ✅ Need type safety (not all strings)
- ✅ Query performance matters
- ✅ Storage costs matter (50-80% smaller)

**Parquet Benefits**:
- Schema stored IN file → reads by column NAME
- Column order irrelevant
- No positional mapping issues
- No backfill needed for new columns
- Glue natively optimized for Parquet

### S3 Source Data Verification

**Pattern**: When debugging ETL corruption, verify source data integrity early:
1. Download specific S3 files showing corruption
2. Search for corrupted values in raw CSV
3. Confirm column positions in source files
4. Compare with Glue Catalog schema positions
5. Map misalignment to understand positional shift

**Example**: Found value "215" at position 43 in 48-column CSV, but Glue expects pivotValues_0 at position 43 (from 60-column catalog)

### Spark Parquet Schema Merging for Variable Schemas

**Critical Configuration**:
```python
# Enable schema merging when reading Parquet files with different schemas
self.glue_context.spark_session.conf.set("spark.sql.parquet.mergeSchema", "true")
```

**Problem Without Schema Merging**:
- Spark reads schema from first file only (or uses Glue catalog as reference)
- Files with additional columns → those columns silently dropped
- Result: Data loss for optional/conditional fields

**With Schema Merging Enabled**:
- Spark reads schemas from ALL Parquet files in partition
- Creates union schema (all columns from all files)
- Fills missing columns with NULL in files that don't have them
- Result: Complete schema, no data loss

**When to Use**:
- ✅ External API data with conditional fields (LinkedIn, Google Ads, etc.)
- ✅ Schema evolution (new fields added over time)
- ✅ Multiple data sources with overlapping but not identical schemas
- ✅ Optional metrics that may be absent when value is 0

**Performance Note**: Small overhead to read all file footers, but essential for correctness with variable schemas.

**Example**: LinkedIn's `oneClickLeads` column only appears in exports when campaigns have lead activity. Without schema merging, this column disappears entirely from partitions where some files lack it.

### CloudWatch Log Analysis for Data Corruption

**Pattern**: Use strategic logging at ETL stages:
- After load: Check DataFrame schema and struct columns
- After transform: Verify key column values (show sample data)
- After joins: Check dimension key presence
- After filters: Analyze which rows filtered and why

**Key Technique**: Use `GlueLogger.info()` for AWS Glue (not `print()` which doesn't work reliably)

**Example Debug Block**:
```python
if self.logger:
    self.logger.info("=" * 70)
    self.logger.info("DEBUG: After load_source_data()")
    self.logger.info(f"All columns count: {len(df.columns)}")
    self.logger.info(f"Has 'target_column': {'target_column' in df.columns}")

    # Check for struct variants (from resolveChoice)
    struct_variants = [col for col in df.columns if 'target' in col.lower()]
    if struct_variants:
        self.logger.info(f"Found variants: {struct_variants}")

    # Show sample data if column exists
    if 'target_column' in df.columns:
        self.logger.info("DEBUG: Sample data:")
        df.select("key_column", "target_column").show(10, truncate=False)

    self.logger.info("=" * 70)
```

**Accessing Logs**:
```bash
# Find log stream
aws logs describe-log-streams \
  --log-group-name /aws-glue/jobs/error \
  --log-stream-name-prefix jr_<job_run_id> \
  --profile Developer-dataplatform \
  --region us-east-1

# Download logs
aws logs get-log-events \
  --log-group-name /aws-glue/jobs/error \
  --log-stream-name jr_<job_run_id> \
  --profile Developer-dataplatform \
  --region us-east-1 \
  --query 'events[*].message' \
  --output text > logs.txt
```

### Schema Comparison Technique

**Pattern**: Compare expected schema (Glue catalog) vs actual schema (DataFrame) to identify missing columns.

**Commands**:
```bash
# Export catalog columns
aws glue get-table \
  --database-name <db_name> \
  --name <table_name> \
  --profile Developer-dataplatform \
  --region us-east-1 \
  --query 'Table.StorageDescriptor.Columns[*].Name' \
  --output text | tr '\t' '\n' | sort > catalog_columns.txt

# Extract DataFrame columns from CloudWatch logs
grep "^ |--" logs.txt | awk '{print $2}' | sed 's/:$//' | sort > dataframe_columns.txt

# Find missing columns (in catalog but not in DataFrame)
comm -23 catalog_columns.txt dataframe_columns.txt

# Find extra columns (in DataFrame but not in catalog)
comm -13 catalog_columns.txt dataframe_columns.txt
```

**Use Cases**:
- Debugging data loss issues
- Verifying schema evolution
- Identifying partition key columns vs data columns
- Understanding schema merge results

### Multi-Source Data Validation

**Pattern**: When data looks wrong in destination, trace backward through all transformations and storage formats.

**Verification Layers**:
1. **Source CSV/JSON** (S3):
   ```bash
   aws s3 cp s3://bucket/path/file.csv /tmp/source.csv
   head -1 /tmp/source.csv | tr ',' '\n' | grep -i "target_column"
   ```

2. **Parquet Files** (after conversion):
   ```bash
   python3 ${JARVIS_HOME}/repos/jobs/utility-scripts/parquet-viewer/parquet-tool.py \
     info /tmp/file.parquet

   python3 ${JARVIS_HOME}/repos/jobs/utility-scripts/parquet-viewer/parquet-tool.py \
     query /tmp/file.parquet \
     "SELECT column_name FROM information_schema.columns WHERE table_name='data'"
   ```

3. **DataFrame** (Glue job logs):
   - Use debug logging (see CloudWatch section above)
   - Check schema: `df.printSchema()` or `df._jdf.schema().treeString()`
   - Sample data: `df.show(10, truncate=False)`

4. **Redshift** (final destination):
   ```bash
   python3 .codex/skills/redshift/scripts/redshift.py describe-table -t table_name
   python3 .codex/skills/redshift/scripts/redshift.py preview -t table_name -l 10
   ```

**Progressive Verification Strategy**:
- Start at destination (Redshift) where issue is observed
- Work backward through each layer
- Pinpoint exact transformation where data loss occurs
- Investigate root cause at that specific layer

### DuckDB for Parquet Debugging

**Why DuckDB?**
- ✅ Fast startup (no Spark cluster overhead)
- ✅ SQL-based (familiar syntax)
- ✅ Direct S3 access (with credentials)
- ✅ Schema introspection easy
- ✅ Works locally (no Glue job deployment)

**Common Debugging Queries**:
```bash
# Schema inspection (all files)
duckdb -c "DESCRIBE SELECT * FROM 's3://bucket/path/*.parquet'"

# Schema inspection (single file)
duckdb -c "DESCRIBE SELECT * FROM 's3://bucket/path/file.parquet'"

# Quick preview
duckdb -c "SELECT * FROM 's3://bucket/path/file.parquet' LIMIT 5"

# Column existence check
duckdb -c "SELECT column_name FROM 's3://bucket/path/*.parquet' WHERE column_name IS NOT NULL LIMIT 1"

# Count non-null values
duckdb -c "SELECT COUNT(*) as total, COUNT(optional_column) as non_null FROM 's3://bucket/path/*.parquet'"

# Schema comparison (two files)
duckdb -c "
  WITH file1_schema AS (SELECT * FROM 's3://bucket/path/fileA.parquet' LIMIT 0),
       file2_schema AS (SELECT * FROM 's3://bucket/path/fileB.parquet' LIMIT 0)
  SELECT 'fileA' as file, column_name FROM (DESCRIBE file1_schema)
  UNION ALL
  SELECT 'fileB' as file, column_name FROM (DESCRIBE file2_schema)
"
```

**Installation**:
```bash
# Via Homebrew
brew install duckdb

# Or use parquet-tools skill
python3 ${JARVIS_HOME}/repos/jobs/utility-scripts/parquet-viewer/parquet-tool.py info file.parquet
```

**S3 Access Configuration**:
```bash
# DuckDB uses AWS credentials from environment
export AWS_PROFILE=Developer-dataplatform
duckdb -c "SELECT * FROM 's3://bucket/path/file.parquet' LIMIT 1"
```

## Quick Start Examples

**Query Redshift** (assumes `.env` configured in `.codex/skills/redshift/scripts/`):
```bash
# List all tables in production schema
python3 .codex/skills/redshift/scripts/redshift.py list-tables

# Describe a dimension table
python3 .codex/skills/redshift/scripts/redshift.py describe-table -t dim_campaign

# Preview fact table data
python3 .codex/skills/redshift/scripts/redshift.py preview -t fact_email_events -l 10

# Count rows with filter
python3 .codex/skills/redshift/scripts/redshift.py count -t dim_account --where "deleted_at IS NULL"

# Run custom analytics query
python3 .codex/skills/redshift/scripts/redshift.py query \
  --sql "SELECT campaign_id, COUNT(*) FROM production.fact_email_events GROUP BY campaign_id LIMIT 20"
```

**Access ETL Jobs**:
```bash
cd ${JARVIS_HOME}/repos/jobs/dataplatform/
# ETL job source code and configurations
```

**AWS Profile** for data platform operations:
```bash
export AWS_PROFILE=Developer-dataplatform
```

**Source**: Complete data platform patterns defined in `.codex/skills/data-platform-engineer.skill/`

---

**Ready to work on data infrastructure!** What pipeline are we building?

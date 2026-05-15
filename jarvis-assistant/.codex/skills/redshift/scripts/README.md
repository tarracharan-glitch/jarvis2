# Redshift Skill Scripts

Python scripts for read-only AWS Redshift database access.

## Setup

### 1. Install Dependencies

Using `uv`:
```bash
cd .claude/skills/redshift/scripts
uv pip install -r requirements.txt
```

Or using pip:
```bash
pip install -r requirements.txt
```

### 2. Configure Credentials

Choose one of the following methods:

#### Method A: .env File (Recommended for Local Development)

1. Copy the example file:
```bash
cp .env.example .env
```

2. Edit `.env` and fill in your credentials:
```bash
# Single Environment
REDSHIFT_HOST=your-cluster.region.redshift.amazonaws.com
REDSHIFT_PORT=5439
REDSHIFT_DATABASE=your_database
REDSHIFT_USER=your_user
REDSHIFT_PASSWORD=your_password
```

Or for multiple environments:
```bash
# Production
REDSHIFT_PROD_HOST=prod-cluster.region.redshift.amazonaws.com
REDSHIFT_PROD_PORT=5439
REDSHIFT_PROD_DATABASE=prod_db
REDSHIFT_PROD_USER=prod_user
REDSHIFT_PROD_PASSWORD=prod_password

# Development
REDSHIFT_DEV_HOST=dev-cluster.region.redshift.amazonaws.com
REDSHIFT_DEV_PORT=5439
REDSHIFT_DEV_DATABASE=dev_db
REDSHIFT_DEV_USER=dev_user
REDSHIFT_DEV_PASSWORD=dev_password
```

**Note**: The `.env` file is gitignored and will not be committed.

#### Method B: Shell Environment Variables (Recommended for Production)

Add to your `~/.zshrc` or `~/.bashrc`:

```bash
# Single Environment
export REDSHIFT_HOST=your-cluster.region.redshift.amazonaws.com
export REDSHIFT_PORT=5439
export REDSHIFT_DATABASE=your_database
export REDSHIFT_USER=your_user
export REDSHIFT_PASSWORD=your_password
```

Or for multiple environments:
```bash
# Production
export REDSHIFT_PROD_HOST=prod-cluster.region.redshift.amazonaws.com
export REDSHIFT_PROD_PORT=5439
export REDSHIFT_PROD_DATABASE=prod_db
export REDSHIFT_PROD_USER=prod_user
export REDSHIFT_PROD_PASSWORD=prod_password

# Development
export REDSHIFT_DEV_HOST=dev-cluster.region.redshift.amazonaws.com
export REDSHIFT_DEV_PORT=5439
export REDSHIFT_DEV_DATABASE=dev_db
export REDSHIFT_DEV_USER=dev_user
export REDSHIFT_DEV_PASSWORD=dev_password
```

Then reload your shell:
```bash
source ~/.zshrc  # or ~/.bashrc
```

### Using Environment Selection

When using multiple environments with prefixed variables:

```bash
# Use production
uv run redshift.py --env prod list-schemas

# Use development
uv run redshift.py --env dev list-schemas

# Use default (unprefixed REDSHIFT_* variables)
uv run redshift.py list-schemas
```

### 3. Test Connection

```bash
uv run redshift.py list-schemas
```

If successful, you should see a list of schemas in your Redshift database.

## Usage

All commands are run through `redshift.py`:

```bash
# From jarvis-assistant root directory
uv run .claude/skills/redshift/scripts/redshift.py <command> [options]

# Or from scripts directory
uv run redshift.py <command> [options]
```

See `SKILL.md` in parent directory for full command reference.

## Security Notes

- Store credentials in environment variables, never hardcode them
- Scripts enforce read-only access (only SELECT queries allowed)
- No write operations (INSERT, UPDATE, DELETE, DROP) are permitted
- Consider using AWS Secrets Manager or similar for production credentials

## Troubleshooting

### Connection Timeout

If you get connection timeouts:
1. Verify the Redshift cluster is accessible from your network
2. Check security group rules allow access from your IP
3. Verify VPC and subnet configuration if using VPC
4. Check that the cluster is not paused

### Authentication Failures

If you get authentication errors:
1. Verify credentials are correct
2. Check that the user has appropriate permissions
3. Ensure the database name is correct

### Missing Dependencies

If you get import errors:
```bash
uv pip install psycopg2-binary
```

Or if that fails (on some systems):
```bash
pip install psycopg2
```

## Development

### Adding New Commands

1. Add method to `RedshiftClient` class in `redshift_client.py`
2. Add command function (e.g., `cmd_new_command`) in `redshift.py`
3. Add argument parser in `main()` function
4. Add command to `command_map` dictionary
5. Update documentation in `SKILL.md`

### Testing

Test with a simple query:
```bash
uv run redshift.py query --sql "SELECT 1 as test"
```

Expected output:
```json
{
  "rows": [
    {
      "test": 1
    }
  ],
  "count": 1
}
```

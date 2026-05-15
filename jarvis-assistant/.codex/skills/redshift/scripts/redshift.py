#!/usr/bin/env python3
"""
Redshift CLI for Jarvis

A command-line interface for AWS Redshift operations. Provides read-only access
to Redshift databases with support for querying, schema inspection, and data preview.

Usage:
    python redshift.py [--env ENV] list-schemas
    python redshift.py [--env ENV] list-tables -s SCHEMA
    python redshift.py [--env ENV] describe-table -s SCHEMA -t TABLE
    python redshift.py [--env ENV] query --sql "SELECT ..."
    python redshift.py [--env ENV] count -s SCHEMA -t TABLE [--where "condition"]
    python redshift.py [--env ENV] preview -s SCHEMA -t TABLE [-l LIMIT]

Environment:
    REDSHIFT_HOST        - Redshift cluster host
    REDSHIFT_PORT        - Redshift port (default: 5439)
    REDSHIFT_DATABASE    - Database name
    REDSHIFT_USER        - Database user
    REDSHIFT_PASSWORD    - Database password

    Or with environment prefix (e.g., --env prod):
    REDSHIFT_PROD_HOST, REDSHIFT_PROD_PORT, etc.
"""

import argparse
import json
import sys
from pathlib import Path
from datetime import datetime, date
from decimal import Decimal

# Add parent directory to path for imports
sys.path.insert(0, str(Path(__file__).parent))

from redshift_client import RedshiftClient


class JSONEncoderWithTypes(json.JSONEncoder):
    """JSON encoder that handles additional types."""

    def default(self, obj):
        if isinstance(obj, (datetime, date)):
            return obj.isoformat()
        if isinstance(obj, Decimal):
            return float(obj)
        if isinstance(obj, bytes):
            return obj.hex()
        return super().default(obj)


def format_output(result: dict, format_type: str = "json") -> str:
    """Format result based on output format."""
    if format_type == "json":
        return json.dumps(result, indent=2, cls=JSONEncoderWithTypes, default=str)
    elif format_type == "csv":
        # Simple CSV output for rows
        if "rows" in result and result["rows"]:
            import csv
            import io

            output = io.StringIO()
            if result["rows"]:
                writer = csv.DictWriter(output, fieldnames=result["rows"][0].keys())
                writer.writeheader()
                writer.writerows(result["rows"])
            return output.getvalue()
        else:
            return json.dumps(result, indent=2, cls=JSONEncoderWithTypes, default=str)
    elif format_type == "table":
        # Simple table format
        if "rows" in result and result["rows"]:
            rows = result["rows"]
            if not rows:
                return "No data"

            # Get column widths
            headers = list(rows[0].keys())
            widths = {h: len(str(h)) for h in headers}
            for row in rows:
                for h in headers:
                    widths[h] = max(widths[h], len(str(row.get(h, ""))))

            # Build table
            lines = []
            header_line = " | ".join(str(h).ljust(widths[h]) for h in headers)
            lines.append(header_line)
            lines.append("-" * len(header_line))
            for row in rows:
                line = " | ".join(str(row.get(h, "")).ljust(widths[h]) for h in headers)
                lines.append(line)

            return "\n".join(lines)
        else:
            return json.dumps(result, indent=2, cls=JSONEncoderWithTypes, default=str)
    else:
        return json.dumps(result, indent=2, cls=JSONEncoderWithTypes, default=str)


def cmd_list_schemas(args):
    """List all schemas."""
    client = RedshiftClient(env=args.env)
    try:
        result = client.list_schemas()
        return result
    finally:
        client.close()


def cmd_list_tables(args):
    """List tables in a schema."""
    client = RedshiftClient(env=args.env)
    try:
        result = client.list_tables(schema=args.schema)
        return result
    finally:
        client.close()


def cmd_describe_table(args):
    """Get table schema."""
    client = RedshiftClient(env=args.env)
    try:
        result = client.describe_table(schema=args.schema, table=args.table)
        return result
    finally:
        client.close()


def cmd_query(args):
    """Execute a SELECT query."""
    client = RedshiftClient(env=args.env)
    try:
        result = client.execute_query(sql=args.sql)
        return result
    finally:
        client.close()


def cmd_count(args):
    """Count rows in a table."""
    client = RedshiftClient(env=args.env)
    try:
        result = client.count_rows(
            schema=args.schema, table=args.table, where_clause=args.where
        )
        return result
    finally:
        client.close()


def cmd_preview(args):
    """Preview table data."""
    client = RedshiftClient(env=args.env)
    try:
        columns = args.columns.split(",") if args.columns else None
        result = client.preview_table(
            schema=args.schema, table=args.table, limit=args.limit, columns=columns
        )
        return result
    finally:
        client.close()


def main():
    """Main CLI entry point."""
    parser = argparse.ArgumentParser(
        description="Redshift CLI for read-only database operations",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )

    # Global options
    parser.add_argument(
        "--env",
        type=str,
        help="Environment name (e.g., prod, dev). Uses REDSHIFT_{ENV}_* env vars",
    )

    # Subcommands
    subparsers = parser.add_subparsers(dest="command", help="Command to execute")

    # list-schemas
    subparsers.add_parser("list-schemas", help="List all schemas in the database")

    # list-tables
    list_tables_parser = subparsers.add_parser(
        "list-tables", help="List tables in a schema"
    )
    list_tables_parser.add_argument(
        "--schema", "-s", help="Schema name (uses REDSHIFT_SCHEMA if not provided)"
    )

    # describe-table
    describe_parser = subparsers.add_parser("describe-table", help="Describe table schema")
    describe_parser.add_argument("--schema", "-s", help="Schema name (uses REDSHIFT_SCHEMA if not provided)")
    describe_parser.add_argument("--table", "-t", required=True, help="Table name")

    # query
    query_parser = subparsers.add_parser("query", help="Execute a SELECT query")
    query_parser.add_argument("--sql", required=True, help="SQL SELECT query")
    query_parser.add_argument(
        "--output", "-o", help="Output file path (JSON format)"
    )
    query_parser.add_argument(
        "--format",
        "-f",
        choices=["json", "csv", "table"],
        default="json",
        help="Output format (default: json)",
    )

    # count
    count_parser = subparsers.add_parser("count", help="Count rows in a table")
    count_parser.add_argument("--schema", "-s", help="Schema name (uses REDSHIFT_SCHEMA if not provided)")
    count_parser.add_argument("--table", "-t", required=True, help="Table name")
    count_parser.add_argument(
        "--where", "-w", help='WHERE clause (without "WHERE" keyword)'
    )

    # preview
    preview_parser = subparsers.add_parser("preview", help="Preview table data")
    preview_parser.add_argument("--schema", "-s", help="Schema name (uses REDSHIFT_SCHEMA if not provided)")
    preview_parser.add_argument("--table", "-t", required=True, help="Table name")
    preview_parser.add_argument(
        "--limit", "-l", type=int, default=10, help="Number of rows (default: 10)"
    )
    preview_parser.add_argument(
        "--columns", "-c", help="Comma-separated column names to include"
    )

    args = parser.parse_args()

    if not args.command:
        parser.print_help()
        return 1

    # Execute command
    try:
        command_map = {
            "list-schemas": cmd_list_schemas,
            "list-tables": cmd_list_tables,
            "describe-table": cmd_describe_table,
            "query": cmd_query,
            "count": cmd_count,
            "preview": cmd_preview,
        }

        cmd_func = command_map.get(args.command)
        if not cmd_func:
            print(f"Unknown command: {args.command}", file=sys.stderr)
            return 1

        result = cmd_func(args)

        # Handle output
        if args.command == "query" and hasattr(args, "output") and args.output:
            # Write to file
            output_path = Path(args.output)
            output_path.write_text(format_output(result, "json"))
            print(f"Results written to {output_path}")
        else:
            # Print to stdout
            output_format = getattr(args, "format", "json")
            print(format_output(result, output_format))

        return 0

    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    sys.exit(main())

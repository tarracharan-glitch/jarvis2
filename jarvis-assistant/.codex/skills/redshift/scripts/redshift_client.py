#!/usr/bin/env python3
"""
Redshift Client for Jarvis

Provides read-only access to AWS Redshift databases with connection pooling
and query execution capabilities.
"""

import os
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional

try:
    import psycopg2
    from psycopg2.extras import RealDictCursor
except ImportError:
    print("Error: psycopg2 is required. Install with: pip install psycopg2-binary", file=sys.stderr)
    sys.exit(1)

# Try to load .env file if python-dotenv is available
try:
    from dotenv import load_dotenv
    # Load from .env file in the scripts directory
    env_path = Path(__file__).parent / ".env"
    if env_path.exists():
        load_dotenv(env_path)
except ImportError:
    # python-dotenv not installed, skip .env loading
    pass


class RedshiftClient:
    """Client for AWS Redshift database operations."""

    def __init__(self, env: Optional[str] = None):
        """
        Initialize Redshift client.

        Args:
            env: Environment name (e.g., 'prod', 'dev'). If provided, looks for
                 REDSHIFT_{ENV}_* environment variables. Otherwise uses REDSHIFT_*.
        """
        self.env = env
        self.connection = None
        self.default_schema = None
        self._connect()
        # Load default schema after connection
        self.default_schema = self._get_env_var("SCHEMA", required=False)

    def _get_env_var(self, name: str, required: bool = True) -> Optional[str]:
        """Get environment variable with optional env prefix."""
        if self.env:
            # Try with env prefix first
            prefixed_name = f"REDSHIFT_{self.env.upper()}_{name}"
            value = os.getenv(prefixed_name)
            if value:
                return value

        # Fall back to unprefixed
        unprefixed_name = f"REDSHIFT_{name}"
        value = os.getenv(unprefixed_name)

        if required and not value:
            env_str = f" or {unprefixed_name}" if self.env else ""
            raise ValueError(
                f"Missing required environment variable: REDSHIFT_{self.env.upper() if self.env else ''}_{name}{env_str}"
            )

        return value

    def _connect(self):
        """Establish connection to Redshift."""
        try:
            host = self._get_env_var("HOST")
            port = self._get_env_var("PORT", required=False) or "5439"
            database = self._get_env_var("DATABASE")
            user = self._get_env_var("USER")
            password = self._get_env_var("PASSWORD")

            self.connection = psycopg2.connect(
                host=host,
                port=int(port),
                database=database,
                user=user,
                password=password,
                connect_timeout=10,
            )
            self.connection.set_session(readonly=True, autocommit=True)

        except Exception as e:
            raise RuntimeError(f"Failed to connect to Redshift: {e}")

    def close(self):
        """Close the connection."""
        if self.connection:
            self.connection.close()
            self.connection = None

    def _execute_query(
        self, query: str, params: Optional[tuple] = None, fetch: bool = True
    ) -> Optional[List[Dict[str, Any]]]:
        """
        Execute a query and return results.

        Args:
            query: SQL query to execute
            params: Query parameters
            fetch: Whether to fetch results

        Returns:
            List of dictionaries (rows) if fetch=True, None otherwise
        """
        if not self.connection:
            raise RuntimeError("Not connected to Redshift")

        cursor = self.connection.cursor(cursor_factory=RealDictCursor)
        try:
            cursor.execute(query, params)
            if fetch:
                results = cursor.fetchall()
                return [dict(row) for row in results]
            return None
        finally:
            cursor.close()

    def list_schemas(self) -> Dict[str, Any]:
        """
        List all schemas in the database.

        Returns:
            Dict with 'schemas' key containing list of schema names
        """
        query = """
            SELECT schema_name
            FROM information_schema.schemata
            WHERE schema_name NOT IN ('pg_catalog', 'information_schema', 'pg_toast')
            ORDER BY schema_name
        """
        results = self._execute_query(query)
        schemas = [row["schema_name"] for row in results]
        return {"schemas": schemas, "count": len(schemas)}

    def list_tables(self, schema: Optional[str] = None) -> Dict[str, Any]:
        """
        List all tables in a schema.

        Args:
            schema: Schema name (uses default schema if not provided)

        Returns:
            Dict with 'tables' key containing list of table info
        """
        schema = schema or self.default_schema
        if not schema:
            raise ValueError("Schema is required. Provide --schema or set REDSHIFT_SCHEMA env variable.")

        query = """
            SELECT
                table_name,
                table_type
            FROM information_schema.tables
            WHERE table_schema = %s
            ORDER BY table_name
        """
        results = self._execute_query(query, (schema,))
        return {"schema": schema, "tables": results, "count": len(results)}

    def describe_table(self, schema: Optional[str] = None, table: str = None) -> Dict[str, Any]:
        """
        Get table schema information.

        Args:
            schema: Schema name (uses default schema if not provided)
            table: Table name

        Returns:
            Dict with table column information
        """
        schema = schema or self.default_schema
        if not schema:
            raise ValueError("Schema is required. Provide --schema or set REDSHIFT_SCHEMA env variable.")
        if not table:
            raise ValueError("Table name is required.")

        query = """
            SELECT
                column_name,
                data_type,
                character_maximum_length,
                is_nullable,
                column_default
            FROM information_schema.columns
            WHERE table_schema = %s AND table_name = %s
            ORDER BY ordinal_position
        """
        results = self._execute_query(query, (schema, table))
        return {
            "schema": schema,
            "table": table,
            "columns": results,
            "column_count": len(results),
        }

    def execute_query(self, sql: str) -> Dict[str, Any]:
        """
        Execute a SELECT query.

        Args:
            sql: SQL SELECT query

        Returns:
            Dict with 'rows' key containing query results

        Raises:
            ValueError: If query is not a SELECT statement
        """
        # Basic validation - only allow SELECT queries
        sql_upper = sql.strip().upper()
        if not sql_upper.startswith("SELECT"):
            raise ValueError("Only SELECT queries are allowed for read-only access")

        # Check for dangerous keywords
        dangerous_keywords = [
            "INSERT",
            "UPDATE",
            "DELETE",
            "DROP",
            "CREATE",
            "ALTER",
            "TRUNCATE",
            "GRANT",
            "REVOKE",
        ]
        for keyword in dangerous_keywords:
            if keyword in sql_upper:
                raise ValueError(f"Query contains forbidden keyword: {keyword}")

        results = self._execute_query(sql)
        return {"rows": results, "count": len(results)}

    def count_rows(
        self, schema: Optional[str] = None, table: str = None, where_clause: Optional[str] = None
    ) -> Dict[str, Any]:
        """
        Count rows in a table.

        Args:
            schema: Schema name (uses default schema if not provided)
            table: Table name
            where_clause: Optional WHERE clause (without 'WHERE' keyword)

        Returns:
            Dict with 'count' key
        """
        schema = schema or self.default_schema
        if not schema:
            raise ValueError("Schema is required. Provide --schema or set REDSHIFT_SCHEMA env variable.")
        if not table:
            raise ValueError("Table name is required.")

        query = f"SELECT COUNT(*) as count FROM {schema}.{table}"
        if where_clause:
            query += f" WHERE {where_clause}"

        results = self._execute_query(query)
        return {"schema": schema, "table": table, "count": results[0]["count"]}

    def preview_table(
        self,
        schema: Optional[str] = None,
        table: str = None,
        limit: int = 10,
        columns: Optional[List[str]] = None,
    ) -> Dict[str, Any]:
        """
        Preview table data.

        Args:
            schema: Schema name (uses default schema if not provided)
            table: Table name
            limit: Number of rows to return
            columns: Optional list of column names to include

        Returns:
            Dict with table preview data
        """
        schema = schema or self.default_schema
        if not schema:
            raise ValueError("Schema is required. Provide --schema or set REDSHIFT_SCHEMA env variable.")
        if not table:
            raise ValueError("Table name is required.")

        column_list = "*" if not columns else ", ".join(columns)
        query = f"SELECT {column_list} FROM {schema}.{table} LIMIT {limit}"

        results = self._execute_query(query)
        return {
            "schema": schema,
            "table": table,
            "rows": results,
            "count": len(results),
            "limit": limit,
        }

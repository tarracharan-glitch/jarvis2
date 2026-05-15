#!/usr/bin/env python3
"""
MongoDB CLI for Jarvis

A command-line interface for MongoDB operations. Provides read-only access
to MongoDB databases with built-in UUID handling.

Usage:
    python mongo.py [--env qa|prod] list-databases
    python mongo.py [--env qa|prod] list-collections -d DATABASE
    python mongo.py [--env qa|prod] schema -d DATABASE -c COLLECTION
    python mongo.py [--env qa|prod] indexes -d DATABASE -c COLLECTION
    python mongo.py [--env qa|prod] stats -d DATABASE
    python mongo.py [--env qa|prod] find -d DATABASE -c COLLECTION [--filter JSON] [--limit N]
    python mongo.py [--env qa|prod] count -d DATABASE -c COLLECTION [--filter JSON]
    python mongo.py [--env qa|prod] aggregate -d DATABASE -c COLLECTION --pipeline JSON

Environment:
    MDB_QA_CONNECTION_STRING   - QA MongoDB connection string
    MDB_PROD_CONNECTION_STRING - Production MongoDB connection string
"""

import argparse
import json
import sys
from pathlib import Path
from datetime import datetime
from bson import ObjectId

# Add parent directory to path for imports
sys.path.insert(0, str(Path(__file__).parent))

from mongo_client import MongoDBClient


class JSONEncoderWithTypes(json.JSONEncoder):
    """JSON encoder that handles MongoDB types."""

    def default(self, obj):
        if isinstance(obj, ObjectId):
            return str(obj)
        if isinstance(obj, datetime):
            return obj.isoformat()
        if isinstance(obj, set):
            return sorted(list(obj))
        if isinstance(obj, bytes):
            return obj.hex()
        return super().default(obj)


def format_output(result: dict) -> str:
    """Format result as JSON string."""
    return json.dumps(result, indent=2, cls=JSONEncoderWithTypes, default=str)


def cmd_list_databases(args):
    """List all databases."""
    client = MongoDBClient(env=args.env)
    try:
        result = client.list_databases()
        return result
    finally:
        client.close()


def cmd_list_collections(args):
    """List collections in a database."""
    client = MongoDBClient(env=args.env)
    try:
        result = client.list_collections(database=args.database)
        return result
    finally:
        client.close()


def cmd_schema(args):
    """Get collection schema."""
    client = MongoDBClient(env=args.env)
    try:
        result = client.get_collection_schema(
            database=args.database,
            collection=args.collection,
            sample_size=args.sample_size,
        )
        return result
    finally:
        client.close()


def cmd_indexes(args):
    """Get collection indexes."""
    client = MongoDBClient(env=args.env)
    try:
        result = client.get_collection_indexes(
            database=args.database,
            collection=args.collection,
        )
        return result
    finally:
        client.close()


def cmd_stats(args):
    """Get database statistics."""
    client = MongoDBClient(env=args.env)
    try:
        result = client.get_database_stats(database=args.database)
        return result
    finally:
        client.close()


def cmd_find(args):
    """Find documents."""
    client = MongoDBClient(env=args.env)
    try:
        # Parse filter JSON if provided
        filter_dict = None
        if args.filter:
            try:
                filter_dict = json.loads(args.filter)
            except json.JSONDecodeError as e:
                return {'ok': False, 'error': f'Invalid filter JSON: {e}'}

        # Parse projection JSON if provided
        projection_dict = None
        if args.projection:
            try:
                projection_dict = json.loads(args.projection)
            except json.JSONDecodeError as e:
                return {'ok': False, 'error': f'Invalid projection JSON: {e}'}

        # Parse sort if provided
        sort_list = None
        if args.sort:
            try:
                sort_list = json.loads(args.sort)
            except json.JSONDecodeError as e:
                return {'ok': False, 'error': f'Invalid sort JSON: {e}'}

        result = client.find(
            database=args.database,
            collection=args.collection,
            filter=filter_dict,
            projection=projection_dict,
            limit=args.limit,
            skip=args.skip,
            sort=sort_list,
        )
        return result
    finally:
        client.close()


def cmd_count(args):
    """Count documents."""
    client = MongoDBClient(env=args.env)
    try:
        # Parse filter JSON if provided
        filter_dict = None
        if args.filter:
            try:
                filter_dict = json.loads(args.filter)
            except json.JSONDecodeError as e:
                return {'ok': False, 'error': f'Invalid filter JSON: {e}'}

        result = client.count(
            database=args.database,
            collection=args.collection,
            filter=filter_dict,
        )
        return result
    finally:
        client.close()


def cmd_aggregate(args):
    """Run aggregation pipeline."""
    client = MongoDBClient(env=args.env)
    try:
        # Parse pipeline JSON
        try:
            pipeline = json.loads(args.pipeline)
        except json.JSONDecodeError as e:
            return {'ok': False, 'error': f'Invalid pipeline JSON: {e}'}

        if not isinstance(pipeline, list):
            return {'ok': False, 'error': 'Pipeline must be a JSON array'}

        result = client.aggregate(
            database=args.database,
            collection=args.collection,
            pipeline=pipeline,
            limit=args.limit,
        )
        return result
    finally:
        client.close()


def main():
    parser = argparse.ArgumentParser(
        description='MongoDB CLI for Jarvis (Read-Only)',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )

    # Global arguments
    parser.add_argument(
        '--env', '-e',
        choices=['qa', 'prod'],
        default='qa',
        help='Environment (default: qa)'
    )

    subparsers = parser.add_subparsers(dest='command', required=True)

    # list-databases command
    list_db_parser = subparsers.add_parser(
        'list-databases',
        help='List all databases with sizes'
    )
    list_db_parser.set_defaults(func=cmd_list_databases)

    # list-collections command
    list_coll_parser = subparsers.add_parser(
        'list-collections',
        help='List collections in a database'
    )
    list_coll_parser.add_argument(
        '--database', '-d',
        required=True,
        help='Database name'
    )
    list_coll_parser.set_defaults(func=cmd_list_collections)

    # schema command
    schema_parser = subparsers.add_parser(
        'schema',
        help='Infer collection schema from samples'
    )
    schema_parser.add_argument(
        '--database', '-d',
        required=True,
        help='Database name'
    )
    schema_parser.add_argument(
        '--collection', '-c',
        required=True,
        help='Collection name'
    )
    schema_parser.add_argument(
        '--sample-size', '-s',
        type=int,
        default=10,
        help='Number of documents to sample (default: 10)'
    )
    schema_parser.set_defaults(func=cmd_schema)

    # indexes command
    indexes_parser = subparsers.add_parser(
        'indexes',
        help='List collection indexes'
    )
    indexes_parser.add_argument(
        '--database', '-d',
        required=True,
        help='Database name'
    )
    indexes_parser.add_argument(
        '--collection', '-c',
        required=True,
        help='Collection name'
    )
    indexes_parser.set_defaults(func=cmd_indexes)

    # stats command
    stats_parser = subparsers.add_parser(
        'stats',
        help='Get database statistics'
    )
    stats_parser.add_argument(
        '--database', '-d',
        required=True,
        help='Database name'
    )
    stats_parser.set_defaults(func=cmd_stats)

    # find command
    find_parser = subparsers.add_parser(
        'find',
        help='Find documents in a collection'
    )
    find_parser.add_argument(
        '--database', '-d',
        required=True,
        help='Database name'
    )
    find_parser.add_argument(
        '--collection', '-c',
        required=True,
        help='Collection name'
    )
    find_parser.add_argument(
        '--filter', '-f',
        help='Query filter as JSON (UUID strings auto-converted)'
    )
    find_parser.add_argument(
        '--projection', '-p',
        help='Fields to include/exclude as JSON'
    )
    find_parser.add_argument(
        '--limit', '-l',
        type=int,
        default=10,
        help='Maximum documents to return (default: 10)'
    )
    find_parser.add_argument(
        '--skip',
        type=int,
        default=0,
        help='Number of documents to skip'
    )
    find_parser.add_argument(
        '--sort',
        help='Sort specification as JSON array of [field, direction] pairs'
    )
    find_parser.set_defaults(func=cmd_find)

    # count command
    count_parser = subparsers.add_parser(
        'count',
        help='Count documents in a collection'
    )
    count_parser.add_argument(
        '--database', '-d',
        required=True,
        help='Database name'
    )
    count_parser.add_argument(
        '--collection', '-c',
        required=True,
        help='Collection name'
    )
    count_parser.add_argument(
        '--filter', '-f',
        help='Query filter as JSON (UUID strings auto-converted)'
    )
    count_parser.set_defaults(func=cmd_count)

    # aggregate command
    agg_parser = subparsers.add_parser(
        'aggregate',
        help='Run an aggregation pipeline'
    )
    agg_parser.add_argument(
        '--database', '-d',
        required=True,
        help='Database name'
    )
    agg_parser.add_argument(
        '--collection', '-c',
        required=True,
        help='Collection name'
    )
    agg_parser.add_argument(
        '--pipeline',
        required=True,
        help='Aggregation pipeline as JSON array'
    )
    agg_parser.add_argument(
        '--limit', '-l',
        type=int,
        default=100,
        help='Maximum results (default: 100)'
    )
    agg_parser.set_defaults(func=cmd_aggregate)

    args = parser.parse_args()

    try:
        result = args.func(args)
        print(format_output(result))

        # Exit with error code if operation failed
        if isinstance(result, dict) and result.get('ok') is False:
            sys.exit(1)

    except ValueError as e:
        print(format_output({'ok': False, 'error': str(e)}), file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(format_output({'ok': False, 'error': str(e)}), file=sys.stderr)
        sys.exit(1)


if __name__ == '__main__':
    main()

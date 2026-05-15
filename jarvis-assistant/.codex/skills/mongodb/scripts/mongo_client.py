"""
MongoDB Client Library for Jarvis

A wrapper around PyMongo that provides simple methods for common MongoDB operations.
Includes built-in UUID handling for transparent conversion between string and Binary formats.
Used by the mongo.py CLI script.
"""

import os
import re
import uuid
from typing import Any, Optional
from bson import Binary
from bson.codec_options import CodecOptions, UuidRepresentation
from pymongo import MongoClient
from pymongo.errors import PyMongoError


# UUID regex pattern for detecting UUID strings
UUID_PATTERN = re.compile(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$'
)


def is_uuid_string(value: str) -> bool:
    """Check if a string is a valid UUID format."""
    return bool(UUID_PATTERN.match(value))


def uuid_to_binary(uuid_str: str) -> Binary:
    """
    Convert a UUID string to MongoDB Binary format.

    Args:
        uuid_str: UUID string (e.g., 'f05868d5-8318-48f5-80b7-a9bd41e4bb1b')

    Returns:
        Binary: MongoDB Binary representation with subtype 3 (legacy UUID)
    """
    return Binary(uuid.UUID(uuid_str).bytes, subtype=3)


def binary_to_uuid(binary: Binary) -> str:
    """
    Convert a MongoDB Binary to UUID string format.

    Args:
        binary: MongoDB Binary object

    Returns:
        str: UUID string in standard format
    """
    if binary.subtype in (3, 4):  # Legacy UUID or standard UUID
        return str(uuid.UUID(bytes=binary))
    return binary.hex()


def convert_uuids_in_filter(obj: Any) -> Any:
    """
    Recursively convert UUID strings in a filter/query to Binary format.

    Args:
        obj: Filter object (dict, list, or value)

    Returns:
        Object with UUID strings converted to Binary
    """
    if isinstance(obj, dict):
        return {k: convert_uuids_in_filter(v) for k, v in obj.items()}
    elif isinstance(obj, list):
        return [convert_uuids_in_filter(item) for item in obj]
    elif isinstance(obj, str) and is_uuid_string(obj):
        return uuid_to_binary(obj)
    return obj


def convert_uuids_in_result(obj: Any) -> Any:
    """
    Recursively convert Binary UUIDs in results to string format.

    Args:
        obj: Result object (dict, list, or value)

    Returns:
        Object with Binary UUIDs converted to strings
    """
    if isinstance(obj, dict):
        return {k: convert_uuids_in_result(v) for k, v in obj.items()}
    elif isinstance(obj, list):
        return [convert_uuids_in_result(item) for item in obj]
    elif isinstance(obj, Binary):
        return binary_to_uuid(obj)
    elif isinstance(obj, bytes):
        # Try to interpret as UUID
        if len(obj) == 16:
            try:
                return str(uuid.UUID(bytes=obj))
            except ValueError:
                return obj.hex()
        return obj.hex()
    return obj


class MongoDBClient:
    """Client for interacting with MongoDB databases."""

    ENV_VARS = {
        'qa': 'MDB_QA_CONNECTION_STRING',
        'prod': 'MDB_PROD_CONNECTION_STRING',
    }

    def __init__(self, env: str = 'qa', connection_string: Optional[str] = None):
        """
        Initialize MongoDB client.

        Args:
            env: Environment name ('qa' or 'prod'). Defaults to 'qa'.
            connection_string: Optional direct connection string. If not provided,
                             reads from environment variable based on env.

        Raises:
            ValueError: If no connection string is provided or found in environment.
        """
        self.env = env

        if connection_string:
            self.connection_string = connection_string
        else:
            env_var = self.ENV_VARS.get(env)
            if not env_var:
                raise ValueError(f"Unknown environment: {env}. Use 'qa' or 'prod'.")

            self.connection_string = os.getenv(env_var)
            if not self.connection_string:
                raise ValueError(
                    f"MongoDB connection string required. Set {env_var} environment variable "
                    f"or pass connection_string to constructor."
                )

        # Configure client with UUID representation
        self.client = MongoClient(self.connection_string)

    def _get_collection(self, database: str, collection: str):
        """Get a collection with proper codec options for UUID handling."""
        db = self.client[database]
        # Use STANDARD representation for consistent UUID handling
        codec_options = CodecOptions(uuid_representation=UuidRepresentation.STANDARD)
        return db.get_collection(collection, codec_options=codec_options)

    def list_databases(self) -> dict:
        """
        List all databases with their sizes.

        Returns:
            dict: Response with databases array containing name and sizeOnDisk
        """
        try:
            databases = []
            for db_info in self.client.list_databases():
                databases.append({
                    'name': db_info['name'],
                    'sizeOnDisk': db_info.get('sizeOnDisk', 0),
                    'sizeOnDiskMB': round(db_info.get('sizeOnDisk', 0) / (1024 * 1024), 2),
                    'empty': db_info.get('empty', False),
                })

            # Sort by size descending
            databases.sort(key=lambda x: x['sizeOnDisk'], reverse=True)

            return {
                'ok': True,
                'env': self.env,
                'databases': databases,
                'totalCount': len(databases),
            }
        except PyMongoError as e:
            return {'ok': False, 'error': str(e)}

    def list_collections(self, database: str) -> dict:
        """
        List all collections in a database.

        Args:
            database: Database name

        Returns:
            dict: Response with collections array
        """
        try:
            db = self.client[database]
            collections = []

            for coll_info in db.list_collections():
                collections.append({
                    'name': coll_info['name'],
                    'type': coll_info.get('type', 'collection'),
                })

            # Sort alphabetically
            collections.sort(key=lambda x: x['name'])

            return {
                'ok': True,
                'env': self.env,
                'database': database,
                'collections': collections,
                'totalCount': len(collections),
            }
        except PyMongoError as e:
            return {'ok': False, 'error': str(e)}

    def get_collection_schema(
        self,
        database: str,
        collection: str,
        sample_size: int = 10
    ) -> dict:
        """
        Infer collection schema by sampling documents.

        Args:
            database: Database name
            collection: Collection name
            sample_size: Number of documents to sample (default: 10)

        Returns:
            dict: Inferred schema with field types
        """
        try:
            coll = self._get_collection(database, collection)

            # Sample documents
            samples = list(coll.find().limit(sample_size))

            if not samples:
                return {
                    'ok': True,
                    'env': self.env,
                    'database': database,
                    'collection': collection,
                    'schema': {},
                    'sampleCount': 0,
                    'message': 'Collection is empty',
                }

            # Infer schema from samples
            schema = {}
            for doc in samples:
                self._infer_types(doc, schema)

            return {
                'ok': True,
                'env': self.env,
                'database': database,
                'collection': collection,
                'schema': schema,
                'sampleCount': len(samples),
            }
        except PyMongoError as e:
            return {'ok': False, 'error': str(e)}

    def _infer_types(self, doc: dict, schema: dict, prefix: str = '') -> None:
        """Recursively infer types from a document."""
        for key, value in doc.items():
            full_key = f"{prefix}.{key}" if prefix else key
            value_type = self._get_type_name(value)

            if full_key not in schema:
                schema[full_key] = {'types': set(), 'sample': None}

            schema[full_key]['types'].add(value_type)

            # Keep a sample value (convert for readability)
            if schema[full_key]['sample'] is None and value is not None:
                if isinstance(value, Binary):
                    schema[full_key]['sample'] = binary_to_uuid(value)
                elif isinstance(value, (dict, list)):
                    schema[full_key]['sample'] = f"<{value_type}>"
                else:
                    sample_str = str(value)
                    schema[full_key]['sample'] = sample_str[:100] if len(sample_str) > 100 else sample_str

            # Recurse into nested documents
            if isinstance(value, dict):
                self._infer_types(value, schema, full_key)

    def _get_type_name(self, value: Any) -> str:
        """Get a readable type name for a value."""
        if value is None:
            return 'null'
        elif isinstance(value, bool):
            return 'boolean'
        elif isinstance(value, int):
            return 'int'
        elif isinstance(value, float):
            return 'double'
        elif isinstance(value, str):
            return 'string'
        elif isinstance(value, Binary):
            if value.subtype in (3, 4):
                return 'uuid'
            return 'binary'
        elif isinstance(value, bytes):
            return 'binary'
        elif isinstance(value, list):
            return 'array'
        elif isinstance(value, dict):
            return 'object'
        else:
            return type(value).__name__

    def get_collection_indexes(self, database: str, collection: str) -> dict:
        """
        List indexes for a collection.

        Args:
            database: Database name
            collection: Collection name

        Returns:
            dict: Response with indexes array
        """
        try:
            coll = self._get_collection(database, collection)
            indexes = []

            for index_info in coll.list_indexes():
                indexes.append({
                    'name': index_info.get('name'),
                    'key': dict(index_info.get('key', {})),
                    'unique': index_info.get('unique', False),
                    'sparse': index_info.get('sparse', False),
                })

            return {
                'ok': True,
                'env': self.env,
                'database': database,
                'collection': collection,
                'indexes': indexes,
                'totalCount': len(indexes),
            }
        except PyMongoError as e:
            return {'ok': False, 'error': str(e)}

    def get_database_stats(self, database: str) -> dict:
        """
        Get statistics for a database.

        Args:
            database: Database name

        Returns:
            dict: Database statistics
        """
        try:
            db = self.client[database]
            stats = db.command('dbStats')

            return {
                'ok': True,
                'env': self.env,
                'database': database,
                'stats': {
                    'collections': stats.get('collections', 0),
                    'objects': stats.get('objects', 0),
                    'avgObjSize': stats.get('avgObjSize', 0),
                    'dataSize': stats.get('dataSize', 0),
                    'dataSizeMB': round(stats.get('dataSize', 0) / (1024 * 1024), 2),
                    'storageSize': stats.get('storageSize', 0),
                    'storageSizeMB': round(stats.get('storageSize', 0) / (1024 * 1024), 2),
                    'indexes': stats.get('indexes', 0),
                    'indexSize': stats.get('indexSize', 0),
                    'indexSizeMB': round(stats.get('indexSize', 0) / (1024 * 1024), 2),
                },
            }
        except PyMongoError as e:
            return {'ok': False, 'error': str(e)}

    def find(
        self,
        database: str,
        collection: str,
        filter: Optional[dict] = None,
        projection: Optional[dict] = None,
        limit: int = 10,
        skip: int = 0,
        sort: Optional[list] = None,
    ) -> dict:
        """
        Find documents in a collection.

        Args:
            database: Database name
            collection: Collection name
            filter: Query filter (UUID strings auto-converted to Binary)
            projection: Fields to include/exclude
            limit: Maximum documents to return (default: 10)
            skip: Number of documents to skip
            sort: Sort specification as list of (field, direction) tuples

        Returns:
            dict: Response with documents array
        """
        try:
            coll = self._get_collection(database, collection)

            # Convert UUID strings in filter
            query_filter = convert_uuids_in_filter(filter or {})

            # Build cursor
            cursor = coll.find(query_filter, projection)

            if sort:
                cursor = cursor.sort(sort)
            if skip:
                cursor = cursor.skip(skip)
            cursor = cursor.limit(limit)

            # Fetch and convert results
            documents = [convert_uuids_in_result(doc) for doc in cursor]

            return {
                'ok': True,
                'env': self.env,
                'database': database,
                'collection': collection,
                'documents': documents,
                'returnedCount': len(documents),
                'filter': filter,  # Original filter for reference
            }
        except PyMongoError as e:
            return {'ok': False, 'error': str(e)}

    def count(
        self,
        database: str,
        collection: str,
        filter: Optional[dict] = None,
    ) -> dict:
        """
        Count documents in a collection.

        Args:
            database: Database name
            collection: Collection name
            filter: Query filter (UUID strings auto-converted to Binary)

        Returns:
            dict: Response with count
        """
        try:
            coll = self._get_collection(database, collection)

            # Convert UUID strings in filter
            query_filter = convert_uuids_in_filter(filter or {})

            count = coll.count_documents(query_filter)

            return {
                'ok': True,
                'env': self.env,
                'database': database,
                'collection': collection,
                'count': count,
                'filter': filter,
            }
        except PyMongoError as e:
            return {'ok': False, 'error': str(e)}

    def aggregate(
        self,
        database: str,
        collection: str,
        pipeline: list,
        limit: int = 100,
    ) -> dict:
        """
        Run an aggregation pipeline.

        Args:
            database: Database name
            collection: Collection name
            pipeline: Aggregation pipeline stages
            limit: Maximum results (adds $limit stage if not present)

        Returns:
            dict: Response with results array
        """
        try:
            coll = self._get_collection(database, collection)

            # Convert UUID strings in pipeline
            converted_pipeline = convert_uuids_in_filter(pipeline)

            # Add limit if not present in pipeline
            has_limit = any('$limit' in stage for stage in converted_pipeline)
            if not has_limit:
                converted_pipeline.append({'$limit': limit})

            # Run aggregation
            cursor = coll.aggregate(converted_pipeline)
            results = [convert_uuids_in_result(doc) for doc in cursor]

            return {
                'ok': True,
                'env': self.env,
                'database': database,
                'collection': collection,
                'results': results,
                'returnedCount': len(results),
            }
        except PyMongoError as e:
            return {'ok': False, 'error': str(e)}

    def close(self):
        """Close the MongoDB connection."""
        if self.client:
            self.client.close()

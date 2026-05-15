"""
Notion Client Library for Jarvis

A wrapper around the Notion SDK that provides simple methods for common Notion operations.
Used by the notion.py CLI script.
"""

import os
import re
import requests
from typing import Optional, List, Dict, Any
from notion_client import Client
from notion_client.errors import APIResponseError


class NotionClient:
    """Client for interacting with Notion API."""

    def __init__(self, token: Optional[str] = None):
        """
        Initialize Notion client.

        Args:
            token: Notion integration token. If not provided, reads from NOTION_TOKEN env var.

        Raises:
            ValueError: If no token is provided or found in environment.
        """
        self.token = token or os.getenv("NOTION_TOKEN")
        if not self.token:
            raise ValueError(
                "Notion integration token required. Set NOTION_TOKEN environment variable "
                "or pass token to constructor."
            )
        self.client = Client(auth=self.token)

    def search(
        self,
        query: str,
        filter_type: Optional[str] = None,
        page_size: int = 10,
    ) -> dict:
        """
        Search pages and databases in Notion.

        Args:
            query: Search query string
            filter_type: Filter by 'page' or 'database' (optional)
            page_size: Number of results (default: 10, max: 100)

        Returns:
            dict: Search results with pages/databases
        """
        try:
            params = {"query": query, "page_size": min(page_size, 100)}
            if filter_type in ("page", "database"):
                params["filter"] = {"property": "object", "value": filter_type}

            response = self.client.search(**params)
            return {
                "ok": True,
                "results": response.get("results", []),
                "has_more": response.get("has_more", False),
                "next_cursor": response.get("next_cursor"),
            }
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def get_page(self, page_id: str) -> dict:
        """
        Retrieve a page by ID.

        Args:
            page_id: Page ID or URL

        Returns:
            dict: Page object with properties
        """
        page_id = self._extract_id(page_id)
        try:
            response = self.client.pages.retrieve(page_id=page_id)
            return {"ok": True, "page": response}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def get_page_content(self, page_id: str, page_size: int = 100) -> dict:
        """
        Get all blocks (content) from a page.

        Args:
            page_id: Page ID or URL
            page_size: Number of blocks per request (default: 100)

        Returns:
            dict: List of block objects
        """
        page_id = self._extract_id(page_id)
        try:
            blocks = []
            cursor = None
            while True:
                params = {"block_id": page_id, "page_size": page_size}
                if cursor:
                    params["start_cursor"] = cursor
                response = self.client.blocks.children.list(**params)
                blocks.extend(response.get("results", []))
                if not response.get("has_more"):
                    break
                cursor = response.get("next_cursor")

            return {"ok": True, "blocks": blocks}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def get_database(self, database_id: str) -> dict:
        """
        Retrieve a database schema by ID.

        Args:
            database_id: Database ID or URL

        Returns:
            dict: Database object with properties schema
        """
        database_id = self._extract_id(database_id)
        try:
            response = self.client.databases.retrieve(database_id=database_id)
            return {"ok": True, "database": response}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def get_data_source(self, data_source_id: str) -> dict:
        """
        Retrieve a data source schema by ID.

        This is the new API endpoint (2025-09-03) that returns the properties schema
        for a data source. Use get_database() first to get the data_source_id.

        Args:
            data_source_id: Data source ID

        Returns:
            dict: Data source object with properties schema including multi_select options
        """
        data_source_id = self._extract_id(data_source_id)
        try:
            url = f"https://api.notion.com/v1/data_sources/{data_source_id}"
            headers = {
                "Authorization": f"Bearer {self.token}",
                "Notion-Version": "2025-09-03",
                "Content-Type": "application/json",
            }
            response = requests.get(url, headers=headers)
            response.raise_for_status()
            return {"ok": True, "data_source": response.json()}
        except requests.exceptions.RequestException as e:
            return {"ok": False, "error": str(e)}

    def query_database(
        self,
        database_id: str,
        filter: Optional[Dict[str, Any]] = None,
        sorts: Optional[List[Dict[str, Any]]] = None,
        page_size: int = 100,
    ) -> dict:
        """
        Query a database with optional filters and sorts.

        Args:
            database_id: Database ID or URL
            filter: Notion filter object (optional)
            sorts: List of sort objects (optional)
            page_size: Results per page (default: 100)

        Returns:
            dict: Query results with database items
        """
        database_id = self._extract_id(database_id)
        try:
            params = {"database_id": database_id, "page_size": min(page_size, 100)}
            if filter:
                params["filter"] = filter
            if sorts:
                params["sorts"] = sorts

            response = self.client.databases.query(**params)
            return {
                "ok": True,
                "results": response.get("results", []),
                "has_more": response.get("has_more", False),
                "next_cursor": response.get("next_cursor"),
            }
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def create_page(
        self,
        parent_id: str,
        title: str,
        properties: Optional[Dict[str, Any]] = None,
        children: Optional[List[Dict[str, Any]]] = None,
        is_database: bool = False,
    ) -> dict:
        """
        Create a new page.

        Args:
            parent_id: Parent page or database ID
            title: Page title
            properties: Additional properties (for database items)
            children: Initial content blocks
            is_database: True if parent is a database

        Returns:
            dict: Created page object
        """
        parent_id = self._extract_id(parent_id)
        try:
            if is_database:
                parent = {"database_id": parent_id}
                page_properties = properties or {}
                # Ensure title is set in properties for database pages
                # Check common title property names: Name, Task name, title
                title_props = ["Name", "Task name", "title"]
                has_title = any(prop in page_properties for prop in title_props)
                if not has_title:
                    # Default to "Task name" for EPD Tasks, fallback to "Name" for others
                    page_properties["Task name"] = {
                        "title": [{"text": {"content": title}}]
                    }
            else:
                parent = {"page_id": parent_id}
                page_properties = {
                    "title": [{"text": {"content": title}}]
                }

            params = {"parent": parent, "properties": page_properties}
            if children:
                params["children"] = children

            response = self.client.pages.create(**params)
            return {"ok": True, "page": response}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def update_page(
        self,
        page_id: str,
        properties: Optional[Dict[str, Any]] = None,
        archived: Optional[bool] = None,
    ) -> dict:
        """
        Update a page's properties.

        Args:
            page_id: Page ID or URL
            properties: Properties to update
            archived: Set to True to archive, False to unarchive

        Returns:
            dict: Updated page object
        """
        page_id = self._extract_id(page_id)
        try:
            params = {"page_id": page_id}
            if properties:
                params["properties"] = properties
            if archived is not None:
                params["archived"] = archived

            response = self.client.pages.update(**params)
            return {"ok": True, "page": response}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def append_blocks(
        self,
        page_id: str,
        children: List[Dict[str, Any]],
    ) -> dict:
        """
        Append content blocks to a page.

        Args:
            page_id: Page ID or URL
            children: List of block objects to append

        Returns:
            dict: Appended blocks
        """
        page_id = self._extract_id(page_id)
        try:
            response = self.client.blocks.children.append(
                block_id=page_id, children=children
            )
            return {"ok": True, "results": response.get("results", [])}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def delete_block(self, block_id: str) -> dict:
        """
        Delete (archive) a block.

        Args:
            block_id: Block ID

        Returns:
            dict: Deletion result
        """
        block_id = self._extract_id(block_id)
        try:
            response = self.client.blocks.delete(block_id=block_id)
            return {"ok": True, "block": response}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def get_block(self, block_id: str) -> dict:
        """
        Retrieve a single block.

        Args:
            block_id: Block ID

        Returns:
            dict: Block object
        """
        block_id = self._extract_id(block_id)
        try:
            response = self.client.blocks.retrieve(block_id=block_id)
            return {"ok": True, "block": response}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def list_users(self, page_size: int = 100) -> dict:
        """
        List all users in the workspace.

        Args:
            page_size: Results per page (default: 100)

        Returns:
            dict: List of user objects
        """
        try:
            response = self.client.users.list(page_size=min(page_size, 100))
            return {
                "ok": True,
                "users": response.get("results", []),
                "has_more": response.get("has_more", False),
            }
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def get_user(self, user_id: str) -> dict:
        """
        Get a specific user by ID.

        Args:
            user_id: User ID

        Returns:
            dict: User object
        """
        try:
            response = self.client.users.retrieve(user_id=user_id)
            return {"ok": True, "user": response}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def get_me(self) -> dict:
        """
        Get the bot user info (integration details).

        Returns:
            dict: Bot user object
        """
        try:
            response = self.client.users.me()
            return {"ok": True, "bot": response}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def create_comment(
        self,
        page_id: str,
        rich_text: List[Dict[str, Any]],
        discussion_id: Optional[str] = None,
    ) -> dict:
        """
        Add a comment to a page or discussion.

        Args:
            page_id: Page ID to comment on
            rich_text: Comment content as rich text blocks
            discussion_id: Reply to existing discussion (optional)

        Returns:
            dict: Created comment object
        """
        page_id = self._extract_id(page_id)
        try:
            params = {"rich_text": rich_text}
            if discussion_id:
                params["discussion_id"] = discussion_id
            else:
                params["parent"] = {"page_id": page_id}

            response = self.client.comments.create(**params)
            return {"ok": True, "comment": response}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def get_comments(self, block_id: str, page_size: int = 100) -> dict:
        """
        Get comments on a page or block.

        Args:
            block_id: Page or block ID
            page_size: Results per page

        Returns:
            dict: List of comments
        """
        block_id = self._extract_id(block_id)
        try:
            response = self.client.comments.list(
                block_id=block_id, page_size=min(page_size, 100)
            )
            return {
                "ok": True,
                "comments": response.get("results", []),
                "has_more": response.get("has_more", False),
            }
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def create_database(
        self,
        parent_id: str,
        title: str,
        properties: Dict[str, Any],
    ) -> dict:
        """
        Create a new database.

        Args:
            parent_id: Parent page ID
            title: Database title
            properties: Database schema (property definitions)

        Returns:
            dict: Created database object
        """
        parent_id = self._extract_id(parent_id)
        try:
            response = self.client.databases.create(
                parent={"page_id": parent_id},
                title=[{"type": "text", "text": {"content": title}}],
                properties=properties,
            )
            return {"ok": True, "database": response}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    def update_database(
        self,
        database_id: str,
        title: Optional[str] = None,
        description: Optional[str] = None,
        properties: Optional[Dict[str, Any]] = None,
    ) -> dict:
        """
        Update database schema or metadata.

        Args:
            database_id: Database ID or URL
            title: New title (optional)
            description: New description (optional)
            properties: Schema changes (optional)

        Returns:
            dict: Updated database object
        """
        database_id = self._extract_id(database_id)
        try:
            params = {"database_id": database_id}
            if title:
                params["title"] = [{"type": "text", "text": {"content": title}}]
            if description:
                params["description"] = [
                    {"type": "text", "text": {"content": description}}
                ]
            if properties:
                params["properties"] = properties

            response = self.client.databases.update(**params)
            return {"ok": True, "database": response}
        except APIResponseError as e:
            return {"ok": False, "error": str(e)}

    @staticmethod
    def _extract_id(id_or_url: str) -> str:
        """
        Extract Notion ID from URL or return as-is if already an ID.

        Args:
            id_or_url: Notion page/database URL or ID

        Returns:
            str: Extracted ID (with hyphens for UUID format)
        """
        # If it's a URL, extract the ID
        if "notion.so" in id_or_url or "notion.site" in id_or_url:
            # Match ID at end of URL (32 hex chars, possibly with hyphens)
            match = re.search(r"([a-f0-9]{32}|[a-f0-9-]{36})(?:\?|$)", id_or_url)
            if match:
                return match.group(1)
            # Try matching ID in path segment
            match = re.search(r"/([a-f0-9]{32})", id_or_url)
            if match:
                return match.group(1)

        # Remove hyphens for consistency if present
        clean_id = id_or_url.replace("-", "")

        # If it's a 32-char hex string, return as-is
        if re.match(r"^[a-f0-9]{32}$", clean_id):
            return clean_id

        return id_or_url

    @staticmethod
    def parse_notion_url(url: str) -> dict:
        """
        Parse a Notion URL to extract workspace, page ID, and block ID.

        Args:
            url: Notion URL

        Returns:
            dict: Parsed components

        Example:
            >>> NotionClient.parse_notion_url(
            ...     "https://notion.so/workspace/Page-Title-abc123def456..."
            ... )
            {'workspace': 'workspace', 'page_id': 'abc123...', 'block_id': None}
        """
        # Pattern for notion.so URLs
        pattern = r"https://(?:www\.)?notion\.(?:so|site)/(?:([^/]+)/)?([^/?#]+)(?:\?.*#([a-f0-9]{32}))?"

        match = re.match(pattern, url)
        if not match:
            return {"error": f"Invalid Notion URL format: {url}"}

        workspace = match.group(1)
        page_slug = match.group(2)
        block_id = match.group(3)

        # Extract page ID from slug (last 32 chars if hex)
        page_id = None
        if page_slug:
            # Remove hyphens and get last 32 chars
            clean_slug = page_slug.replace("-", "")
            if len(clean_slug) >= 32:
                potential_id = clean_slug[-32:]
                if re.match(r"^[a-f0-9]{32}$", potential_id):
                    page_id = potential_id

        return {
            "workspace": workspace,
            "page_id": page_id,
            "block_id": block_id,
        }

    @staticmethod
    def make_text_block(text: str, block_type: str = "paragraph") -> dict:
        """
        Helper to create a text block.

        Args:
            text: Block text content
            block_type: Type of block (paragraph, heading_1, heading_2, heading_3, bulleted_list_item, numbered_list_item)

        Returns:
            dict: Block object ready for API
        """
        return {
            "object": "block",
            "type": block_type,
            block_type: {
                "rich_text": [{"type": "text", "text": {"content": text}}]
            },
        }

    @staticmethod
    def make_rich_text(text: str) -> List[Dict[str, Any]]:
        """
        Helper to create rich text array.

        Args:
            text: Plain text content

        Returns:
            list: Rich text array for API
        """
        return [{"type": "text", "text": {"content": text}}]

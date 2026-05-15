#!/usr/bin/env python3
"""
Notion CLI for Jarvis

A command-line interface for Notion operations. Replaces MCP Notion tools with
native Python scripts.

Usage:
    python notion.py search "query" --filter page
    python notion.py get-page PAGE_ID_OR_URL
    python notion.py get-content PAGE_ID_OR_URL
    python notion.py get-database DATABASE_ID_OR_URL
    python notion.py query-database DATABASE_ID_OR_URL --filter '{"property": "Status", "select": {"equals": "Done"}}'
    python notion.py create-page PARENT_ID --title "Page Title"
    python notion.py update-page PAGE_ID --archive
    python notion.py append-blocks PAGE_ID --text "New paragraph"
    python notion.py list-users
    python notion.py get-user USER_ID
    python notion.py get-me
    python notion.py create-comment PAGE_ID --text "Comment text"
    python notion.py get-comments PAGE_ID
    python notion.py parse-url "https://notion.so/..."

Environment:
    NOTION_TOKEN - Required: Notion integration token
"""

import argparse
import json
import sys
from pathlib import Path

# Add parent directory to path for imports
sys.path.insert(0, str(Path(__file__).parent))

from client import NotionClient


def cmd_search(args):
    """Search Notion workspace."""
    client = NotionClient()
    result = client.search(
        query=args.query,
        filter_type=args.filter,
        page_size=args.limit,
    )
    return result


def cmd_get_page(args):
    """Get a page by ID or URL."""
    client = NotionClient()
    result = client.get_page(page_id=args.page_id)
    return result


def cmd_get_content(args):
    """Get page content (blocks)."""
    client = NotionClient()
    result = client.get_page_content(page_id=args.page_id)
    return result


def cmd_get_database(args):
    """Get database schema."""
    client = NotionClient()
    result = client.get_database(database_id=args.database_id)
    return result


def cmd_get_data_source(args):
    """Get data source schema with property options."""
    client = NotionClient()
    result = client.get_data_source(data_source_id=args.data_source_id)
    return result


def cmd_query_database(args):
    """Query a database."""
    client = NotionClient()
    filter_obj = json.loads(args.filter) if args.filter else None
    sorts_obj = json.loads(args.sorts) if args.sorts else None
    result = client.query_database(
        database_id=args.database_id,
        filter=filter_obj,
        sorts=sorts_obj,
        page_size=args.limit,
    )
    return result


def cmd_create_page(args):
    """Create a new page."""
    client = NotionClient()
    properties = json.loads(args.properties) if args.properties else None
    children = None
    if args.text:
        children = [NotionClient.make_text_block(args.text)]

    result = client.create_page(
        parent_id=args.parent_id,
        title=args.title,
        properties=properties,
        children=children,
        is_database=args.in_database,
    )
    return result


def cmd_update_page(args):
    """Update a page."""
    client = NotionClient()
    properties = json.loads(args.properties) if args.properties else None
    archived = None
    if args.archive:
        archived = True
    elif args.unarchive:
        archived = False

    result = client.update_page(
        page_id=args.page_id,
        properties=properties,
        archived=archived,
    )
    return result


def cmd_append_blocks(args):
    """Append blocks to a page."""
    client = NotionClient()

    if args.blocks:
        children = json.loads(args.blocks)
    elif args.text:
        children = [NotionClient.make_text_block(args.text, args.block_type)]
    else:
        return {"ok": False, "error": "Either --text or --blocks required"}

    result = client.append_blocks(page_id=args.page_id, children=children)
    return result


def cmd_delete_block(args):
    """Delete a block."""
    client = NotionClient()
    result = client.delete_block(block_id=args.block_id)
    return result


def cmd_get_block(args):
    """Get a block."""
    client = NotionClient()
    result = client.get_block(block_id=args.block_id)
    return result


def cmd_list_users(args):
    """List workspace users."""
    client = NotionClient()
    result = client.list_users(page_size=args.limit)
    return result


def cmd_get_user(args):
    """Get user by ID."""
    client = NotionClient()
    result = client.get_user(user_id=args.user_id)
    return result


def cmd_get_me(args):
    """Get bot user info."""
    client = NotionClient()
    result = client.get_me()
    return result


def cmd_create_comment(args):
    """Create a comment on a page."""
    client = NotionClient()
    rich_text = NotionClient.make_rich_text(args.text)
    result = client.create_comment(
        page_id=args.page_id,
        rich_text=rich_text,
        discussion_id=args.discussion_id,
    )
    return result


def cmd_get_comments(args):
    """Get comments on a page."""
    client = NotionClient()
    result = client.get_comments(block_id=args.page_id, page_size=args.limit)
    return result


def cmd_create_database(args):
    """Create a new database."""
    client = NotionClient()
    properties = json.loads(args.properties)
    result = client.create_database(
        parent_id=args.parent_id,
        title=args.title,
        properties=properties,
    )
    return result


def cmd_update_database(args):
    """Update a database."""
    client = NotionClient()
    properties = json.loads(args.properties) if args.properties else None
    result = client.update_database(
        database_id=args.database_id,
        title=args.title,
        description=args.description,
        properties=properties,
    )
    return result


def cmd_parse_url(args):
    """Parse a Notion URL."""
    result = NotionClient.parse_notion_url(args.url)
    return result


def main():
    parser = argparse.ArgumentParser(
        description="Notion CLI for Jarvis",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    subparsers = parser.add_subparsers(dest="command", required=True)

    # search command
    search_parser = subparsers.add_parser("search", help="Search Notion workspace")
    search_parser.add_argument("query", help="Search query")
    search_parser.add_argument(
        "--filter", "-f", choices=["page", "database"], help="Filter by type"
    )
    search_parser.add_argument(
        "--limit", "-l", type=int, default=10, help="Max results (default: 10)"
    )
    search_parser.set_defaults(func=cmd_search)

    # get-page command
    get_page_parser = subparsers.add_parser("get-page", help="Get page by ID or URL")
    get_page_parser.add_argument("page_id", help="Page ID or URL")
    get_page_parser.set_defaults(func=cmd_get_page)

    # get-content command
    get_content_parser = subparsers.add_parser(
        "get-content", help="Get page content blocks"
    )
    get_content_parser.add_argument("page_id", help="Page ID or URL")
    get_content_parser.set_defaults(func=cmd_get_content)

    # get-database command
    get_db_parser = subparsers.add_parser("get-database", help="Get database schema")
    get_db_parser.add_argument("database_id", help="Database ID or URL")
    get_db_parser.set_defaults(func=cmd_get_database)

    # get-data-source command
    get_ds_parser = subparsers.add_parser(
        "get-data-source", help="Get data source schema with property options"
    )
    get_ds_parser.add_argument("data_source_id", help="Data source ID")
    get_ds_parser.set_defaults(func=cmd_get_data_source)

    # query-database command
    query_db_parser = subparsers.add_parser("query-database", help="Query a database")
    query_db_parser.add_argument("database_id", help="Database ID or URL")
    query_db_parser.add_argument("--filter", "-f", help="Filter JSON object")
    query_db_parser.add_argument("--sorts", "-s", help="Sorts JSON array")
    query_db_parser.add_argument(
        "--limit", "-l", type=int, default=100, help="Max results (default: 100)"
    )
    query_db_parser.set_defaults(func=cmd_query_database)

    # create-page command
    create_page_parser = subparsers.add_parser("create-page", help="Create a new page")
    create_page_parser.add_argument("parent_id", help="Parent page or database ID")
    create_page_parser.add_argument("--title", "-t", required=True, help="Page title")
    create_page_parser.add_argument("--text", help="Initial text content")
    create_page_parser.add_argument("--properties", "-p", help="Properties JSON")
    create_page_parser.add_argument(
        "--in-database",
        action="store_true",
        help="Parent is a database (not a page)",
    )
    create_page_parser.set_defaults(func=cmd_create_page)

    # update-page command
    update_page_parser = subparsers.add_parser("update-page", help="Update a page")
    update_page_parser.add_argument("page_id", help="Page ID or URL")
    update_page_parser.add_argument("--properties", "-p", help="Properties JSON")
    update_page_parser.add_argument(
        "--archive", action="store_true", help="Archive the page"
    )
    update_page_parser.add_argument(
        "--unarchive", action="store_true", help="Unarchive the page"
    )
    update_page_parser.set_defaults(func=cmd_update_page)

    # append-blocks command
    append_parser = subparsers.add_parser("append-blocks", help="Append blocks to page")
    append_parser.add_argument("page_id", help="Page ID or URL")
    append_parser.add_argument("--text", help="Text to append as paragraph")
    append_parser.add_argument(
        "--block-type",
        "-b",
        default="paragraph",
        choices=[
            "paragraph",
            "heading_1",
            "heading_2",
            "heading_3",
            "bulleted_list_item",
            "numbered_list_item",
        ],
        help="Block type for --text (default: paragraph)",
    )
    append_parser.add_argument("--blocks", help="Blocks JSON array")
    append_parser.set_defaults(func=cmd_append_blocks)

    # delete-block command
    delete_block_parser = subparsers.add_parser("delete-block", help="Delete a block")
    delete_block_parser.add_argument("block_id", help="Block ID")
    delete_block_parser.set_defaults(func=cmd_delete_block)

    # get-block command
    get_block_parser = subparsers.add_parser("get-block", help="Get a block")
    get_block_parser.add_argument("block_id", help="Block ID")
    get_block_parser.set_defaults(func=cmd_get_block)

    # list-users command
    list_users_parser = subparsers.add_parser("list-users", help="List workspace users")
    list_users_parser.add_argument(
        "--limit", "-l", type=int, default=100, help="Max results (default: 100)"
    )
    list_users_parser.set_defaults(func=cmd_list_users)

    # get-user command
    get_user_parser = subparsers.add_parser("get-user", help="Get user by ID")
    get_user_parser.add_argument("user_id", help="User ID")
    get_user_parser.set_defaults(func=cmd_get_user)

    # get-me command
    get_me_parser = subparsers.add_parser("get-me", help="Get bot user info")
    get_me_parser.set_defaults(func=cmd_get_me)

    # create-comment command
    create_comment_parser = subparsers.add_parser(
        "create-comment", help="Create comment on page"
    )
    create_comment_parser.add_argument("page_id", help="Page ID")
    create_comment_parser.add_argument("--text", "-t", required=True, help="Comment text")
    create_comment_parser.add_argument(
        "--discussion-id", "-d", help="Discussion ID for reply"
    )
    create_comment_parser.set_defaults(func=cmd_create_comment)

    # get-comments command
    get_comments_parser = subparsers.add_parser(
        "get-comments", help="Get comments on page"
    )
    get_comments_parser.add_argument("page_id", help="Page ID")
    get_comments_parser.add_argument(
        "--limit", "-l", type=int, default=100, help="Max results (default: 100)"
    )
    get_comments_parser.set_defaults(func=cmd_get_comments)

    # create-database command
    create_db_parser = subparsers.add_parser(
        "create-database", help="Create a new database"
    )
    create_db_parser.add_argument("parent_id", help="Parent page ID")
    create_db_parser.add_argument("--title", "-t", required=True, help="Database title")
    create_db_parser.add_argument(
        "--properties", "-p", required=True, help="Schema properties JSON"
    )
    create_db_parser.set_defaults(func=cmd_create_database)

    # update-database command
    update_db_parser = subparsers.add_parser("update-database", help="Update a database")
    update_db_parser.add_argument("database_id", help="Database ID or URL")
    update_db_parser.add_argument("--title", "-t", help="New title")
    update_db_parser.add_argument("--description", "-d", help="New description")
    update_db_parser.add_argument("--properties", "-p", help="Schema changes JSON")
    update_db_parser.set_defaults(func=cmd_update_database)

    # parse-url command
    parse_url_parser = subparsers.add_parser("parse-url", help="Parse Notion URL")
    parse_url_parser.add_argument("url", help="Notion URL")
    parse_url_parser.set_defaults(func=cmd_parse_url)

    args = parser.parse_args()

    try:
        result = args.func(args)
        print(json.dumps(result, indent=2, default=str))

        # Exit with error code if operation failed
        if isinstance(result, dict) and result.get("ok") is False:
            sys.exit(1)

    except json.JSONDecodeError as e:
        print(
            json.dumps({"ok": False, "error": f"Invalid JSON: {e}"}),
            file=sys.stderr,
        )
        sys.exit(1)
    except ValueError as e:
        print(json.dumps({"ok": False, "error": str(e)}), file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(json.dumps({"ok": False, "error": str(e)}), file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()

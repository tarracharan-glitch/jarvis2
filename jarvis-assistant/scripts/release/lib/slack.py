#!/usr/bin/env python3
"""
Slack CLI for Jarvis

A command-line interface for Slack operations. Replaces MCP Slack tools with
native Python scripts.

Usage:
    python slack.py post --channel CHANNEL --message "Hello"
    python slack.py reply --channel CHANNEL --thread-ts TS --message "Reply"
    python slack.py react --channel CHANNEL --timestamp TS --emoji thumbsup
    python slack.py history --channel CHANNEL --limit 20
    python slack.py thread --channel CHANNEL --thread-ts TS
    python slack.py channels --limit 50
    python slack.py users --limit 50
    python slack.py user --user-id USER_ID
    python slack.py parse-url "https://workspace.slack.com/archives/C123/p1234567890123456"

Environment:
    SLACK_BOT_TOKEN - Required: Slack bot token (xoxb-...)
"""

import argparse
import json
import sys
from pathlib import Path

# Add parent directory to path for imports
sys.path.insert(0, str(Path(__file__).parent))

from slack_client import SlackClient
from format_validator import validate_message, print_validation_results


def cmd_post(args):
    """Post a message to a channel."""
    # Validate and auto-fix formatting (enabled by default)
    auto_fix = not args.no_auto_fix
    fixed_message, warnings = validate_message(args.message, auto_fix=auto_fix)

    if warnings:
        print_validation_results(args.message, fixed_message, warnings, auto_fix)

        if auto_fix:
            # Validate again to check if there are any remaining issues
            _, remaining_issues = validate_message(fixed_message, auto_fix=False)
            if remaining_issues:
                print("\n❌ FAILED: Unable to auto-fix all formatting issues.", file=sys.stderr)
                print("Please fix the remaining issues manually or use --no-auto-fix to see details.\n", file=sys.stderr)
                sys.exit(1)
        else:
            # No auto-fix, just show warnings and fail
            print("\n❌ FAILED: Message contains Markdown formatting that won't work in Slack.", file=sys.stderr)
            print("Remove --no-auto-fix flag to automatically fix these issues.\n", file=sys.stderr)
            sys.exit(1)

    client = SlackClient()
    result = client.post_message(
        channel=args.channel,
        text=fixed_message if auto_fix else args.message,
    )
    return result


def cmd_reply(args):
    """Reply to a thread."""
    # Validate and auto-fix formatting (enabled by default)
    auto_fix = not args.no_auto_fix
    fixed_message, warnings = validate_message(args.message, auto_fix=auto_fix)

    if warnings:
        print_validation_results(args.message, fixed_message, warnings, auto_fix)

        if auto_fix:
            # Validate again to check if there are any remaining issues
            _, remaining_issues = validate_message(fixed_message, auto_fix=False)
            if remaining_issues:
                print("\n❌ FAILED: Unable to auto-fix all formatting issues.", file=sys.stderr)
                print("Please fix the remaining issues manually or use --no-auto-fix to see details.\n", file=sys.stderr)
                sys.exit(1)
        else:
            # No auto-fix, just show warnings and fail
            print("\n❌ FAILED: Message contains Markdown formatting that won't work in Slack.", file=sys.stderr)
            print("Remove --no-auto-fix flag to automatically fix these issues.\n", file=sys.stderr)
            sys.exit(1)

    client = SlackClient()
    result = client.reply_to_thread(
        channel=args.channel,
        thread_ts=args.thread_ts,
        text=fixed_message if auto_fix else args.message,
    )
    return result


def cmd_react(args):
    """Add a reaction to a message."""
    client = SlackClient()
    result = client.add_reaction(
        channel=args.channel,
        timestamp=args.timestamp,
        emoji=args.emoji,
    )
    return result


def cmd_history(args):
    """Get channel history."""
    client = SlackClient()
    result = client.get_channel_history(
        channel=args.channel,
        limit=args.limit,
    )
    return result


def cmd_thread(args):
    """Get thread replies."""
    client = SlackClient()
    result = client.get_thread_replies(
        channel=args.channel,
        thread_ts=args.thread_ts,
    )
    return result


def cmd_channels(args):
    """List channels."""
    client = SlackClient()
    result = client.list_channels(limit=args.limit)
    return result


def cmd_users(args):
    """List users."""
    client = SlackClient()
    result = client.get_users(limit=args.limit)
    return result


def cmd_user(args):
    """Get user profile."""
    client = SlackClient()
    result = client.get_user_profile(user_id=args.user_id)
    return result


def cmd_parse_url(args):
    """Parse a Slack URL."""
    result = SlackClient.parse_slack_url(args.url)
    return result


def cmd_join(args):
    """Join a public channel."""
    client = SlackClient()
    result = client.join_channel(channel=args.channel)
    return result


def cmd_update(args):
    """Update/edit a message."""
    client = SlackClient()
    result = client.update_message(
        channel=args.channel,
        timestamp=args.timestamp,
        text=args.message,
    )
    return result


def cmd_delete(args):
    """Delete a message."""
    client = SlackClient()
    result = client.delete_message(
        channel=args.channel,
        timestamp=args.timestamp,
    )
    return result


def main():
    parser = argparse.ArgumentParser(
        description="Slack CLI for Jarvis",
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog=__doc__,
    )
    subparsers = parser.add_subparsers(dest="command", required=True)

    # post command
    post_parser = subparsers.add_parser("post", help="Post a message to a channel")
    post_parser.add_argument("--channel", "-c", required=True, help="Channel ID")
    post_parser.add_argument("--message", "-m", required=True, help="Message text")
    post_parser.add_argument(
        "--no-auto-fix",
        action="store_true",
        help="Disable automatic Markdown -> mrkdwn formatting fixes (show warnings only)"
    )
    post_parser.set_defaults(func=cmd_post)

    # reply command
    reply_parser = subparsers.add_parser("reply", help="Reply to a thread")
    reply_parser.add_argument("--channel", "-c", required=True, help="Channel ID")
    reply_parser.add_argument(
        "--thread-ts", "-t", required=True, help="Thread timestamp"
    )
    reply_parser.add_argument("--message", "-m", required=True, help="Reply text")
    reply_parser.add_argument(
        "--no-auto-fix",
        action="store_true",
        help="Disable automatic Markdown -> mrkdwn formatting fixes (show warnings only)"
    )
    reply_parser.set_defaults(func=cmd_reply)

    # react command
    react_parser = subparsers.add_parser("react", help="Add reaction to a message")
    react_parser.add_argument("--channel", "-c", required=True, help="Channel ID")
    react_parser.add_argument(
        "--timestamp", "-t", required=True, help="Message timestamp"
    )
    react_parser.add_argument(
        "--emoji", "-e", required=True, help="Emoji name (without colons)"
    )
    react_parser.set_defaults(func=cmd_react)

    # history command
    history_parser = subparsers.add_parser("history", help="Get channel history")
    history_parser.add_argument("--channel", "-c", required=True, help="Channel ID")
    history_parser.add_argument(
        "--limit", "-l", type=int, default=10, help="Number of messages (default: 10)"
    )
    history_parser.set_defaults(func=cmd_history)

    # thread command
    thread_parser = subparsers.add_parser("thread", help="Get thread replies")
    thread_parser.add_argument("--channel", "-c", required=True, help="Channel ID")
    thread_parser.add_argument(
        "--thread-ts", "-t", required=True, help="Thread timestamp"
    )
    thread_parser.set_defaults(func=cmd_thread)

    # channels command
    channels_parser = subparsers.add_parser("channels", help="List channels")
    channels_parser.add_argument(
        "--limit", "-l", type=int, default=100, help="Max channels (default: 100)"
    )
    channels_parser.set_defaults(func=cmd_channels)

    # users command
    users_parser = subparsers.add_parser("users", help="List users")
    users_parser.add_argument(
        "--limit", "-l", type=int, default=100, help="Max users (default: 100)"
    )
    users_parser.set_defaults(func=cmd_users)

    # user command
    user_parser = subparsers.add_parser("user", help="Get user profile")
    user_parser.add_argument("--user-id", "-u", required=True, help="User ID")
    user_parser.set_defaults(func=cmd_user)

    # parse-url command
    parse_parser = subparsers.add_parser("parse-url", help="Parse Slack URL")
    parse_parser.add_argument("url", help="Slack message URL")
    parse_parser.set_defaults(func=cmd_parse_url)

    # join command
    join_parser = subparsers.add_parser("join", help="Join a public channel")
    join_parser.add_argument("--channel", "-c", required=True, help="Channel ID")
    join_parser.set_defaults(func=cmd_join)

    # update command
    update_parser = subparsers.add_parser("update", help="Update/edit a message")
    update_parser.add_argument("--channel", "-c", required=True, help="Channel ID")
    update_parser.add_argument(
        "--timestamp", "-t", required=True, help="Message timestamp to edit"
    )
    update_parser.add_argument("--message", "-m", required=True, help="New message text")
    update_parser.set_defaults(func=cmd_update)

    # delete command
    delete_parser = subparsers.add_parser("delete", help="Delete a message")
    delete_parser.add_argument("--channel", "-c", required=True, help="Channel ID")
    delete_parser.add_argument(
        "--timestamp", "-t", required=True, help="Message timestamp to delete"
    )
    delete_parser.set_defaults(func=cmd_delete)

    args = parser.parse_args()

    try:
        result = args.func(args)
        print(json.dumps(result, indent=2, default=str))

        # Exit with error code if operation failed
        if isinstance(result, dict) and result.get("ok") is False:
            sys.exit(1)

    except ValueError as e:
        print(json.dumps({"ok": False, "error": str(e)}), file=sys.stderr)
        sys.exit(1)
    except Exception as e:
        print(json.dumps({"ok": False, "error": str(e)}), file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()

"""
Slack Client Library for Jarvis

A wrapper around the Slack SDK that provides simple methods for common Slack operations.
Used by the slack.py CLI script.
"""

import os
import re
from typing import Optional
from slack_sdk import WebClient
from slack_sdk.errors import SlackApiError


class SlackClient:
    """Client for interacting with Slack API."""

    def __init__(self, token: Optional[str] = None):
        """
        Initialize Slack client.

        Args:
            token: Slack bot token. If not provided, reads from SLACK_BOT_TOKEN env var.

        Raises:
            ValueError: If no token is provided or found in environment.
        """
        self.token = token or os.getenv("SLACK_BOT_TOKEN")
        if not self.token:
            raise ValueError(
                "Slack bot token required. Set SLACK_BOT_TOKEN environment variable "
                "or pass token to constructor."
            )
        self.client = WebClient(token=self.token)

    def join_channel(self, channel: str) -> dict:
        """
        Join a public channel.

        Args:
            channel: Channel ID (e.g., C08P9TT6Y9X)

        Returns:
            dict: Slack API response with ok and channel fields

        Note:
            Only works for public channels. Private channels require an invitation.
        """
        try:
            response = self.client.conversations_join(channel=channel)
            return {
                "ok": response["ok"],
                "channel": response.get("channel", {}),
                "already_in_channel": response.get("already_in_channel", False),
            }
        except SlackApiError as e:
            return {"ok": False, "error": str(e.response["error"])}

    def post_message(self, channel: str, text: str) -> dict:
        """
        Post a message to a Slack channel.

        Args:
            channel: Channel ID (e.g., C08P9TT6Y9X)
            text: Message text

        Returns:
            dict: Slack API response with ok, channel, ts, message fields
        """
        try:
            response = self.client.chat_postMessage(channel=channel, text=text)
            return {
                "ok": response["ok"],
                "channel": response["channel"],
                "ts": response["ts"],
                "message": response.get("message", {}),
            }
        except SlackApiError as e:
            return {"ok": False, "error": str(e.response["error"])}

    def reply_to_thread(
        self,
        channel: str,
        thread_ts: str,
        text: str,
    ) -> dict:
        """
        Reply to a thread in Slack.

        Args:
            channel: Channel ID
            thread_ts: Timestamp of parent message (e.g., 1765463960.604029)
            text: Reply text

        Returns:
            dict: Slack API response
        """
        try:
            response = self.client.chat_postMessage(
                channel=channel, text=text, thread_ts=thread_ts
            )
            return {
                "ok": response["ok"],
                "channel": response["channel"],
                "ts": response["ts"],
                "thread_ts": response.get("thread_ts"),
                "message": response.get("message", {}),
            }
        except SlackApiError as e:
            return {"ok": False, "error": str(e.response["error"])}

    def update_message(self, channel: str, timestamp: str, text: str) -> dict:
        """
        Update/edit an existing message.

        Args:
            channel: Channel ID
            timestamp: Message timestamp to edit
            text: New message text

        Returns:
            dict: Slack API response
        """
        try:
            response = self.client.chat_update(
                channel=channel, ts=timestamp, text=text
            )
            return {
                "ok": response["ok"],
                "channel": response["channel"],
                "ts": response["ts"],
                "text": response.get("text"),
            }
        except SlackApiError as e:
            return {"ok": False, "error": str(e.response["error"])}

    def delete_message(self, channel: str, timestamp: str) -> dict:
        """
        Delete a message.

        Args:
            channel: Channel ID
            timestamp: Message timestamp to delete

        Returns:
            dict: Slack API response

        Note:
            Can only delete messages posted by this bot.
        """
        try:
            response = self.client.chat_delete(channel=channel, ts=timestamp)
            return {
                "ok": response["ok"],
                "channel": response["channel"],
                "ts": response["ts"],
            }
        except SlackApiError as e:
            return {"ok": False, "error": str(e.response["error"])}

    def add_reaction(self, channel: str, timestamp: str, emoji: str) -> dict:
        """
        Add a reaction emoji to a message.

        Args:
            channel: Channel ID
            timestamp: Message timestamp
            emoji: Emoji name without colons (e.g., 'thumbsup' not ':thumbsup:')

        Returns:
            dict: Slack API response
        """
        # Strip colons if provided
        emoji = emoji.strip(":")
        try:
            response = self.client.reactions_add(
                channel=channel, timestamp=timestamp, name=emoji
            )
            return {"ok": response["ok"]}
        except SlackApiError as e:
            return {"ok": False, "error": str(e.response["error"])}

    def get_channel_history(self, channel: str, limit: int = 10) -> dict:
        """
        Get recent messages from a channel.

        Args:
            channel: Channel ID
            limit: Number of messages to retrieve (default: 10, max: 200)

        Returns:
            dict: Slack API response with messages array
        """
        try:
            response = self.client.conversations_history(
                channel=channel, limit=min(limit, 200)
            )
            return {
                "ok": response["ok"],
                "messages": response.get("messages", []),
                "has_more": response.get("has_more", False),
            }
        except SlackApiError as e:
            return {"ok": False, "error": str(e.response["error"])}

    def get_thread_replies(self, channel: str, thread_ts: str) -> dict:
        """
        Get all replies in a message thread.

        Args:
            channel: Channel ID
            thread_ts: Timestamp of parent message

        Returns:
            dict: Slack API response with messages array (includes parent)
        """
        try:
            response = self.client.conversations_replies(
                channel=channel, ts=thread_ts
            )
            return {
                "ok": response["ok"],
                "messages": response.get("messages", []),
                "has_more": response.get("has_more", False),
            }
        except SlackApiError as e:
            return {"ok": False, "error": str(e.response["error"])}

    def list_channels(self, limit: int = 100) -> dict:
        """
        List public channels in the workspace.

        Args:
            limit: Maximum number of channels (default: 100, max: 200)

        Returns:
            dict: Slack API response with channels array
        """
        try:
            response = self.client.conversations_list(
                limit=min(limit, 200), types="public_channel"
            )
            return {
                "ok": response["ok"],
                "channels": response.get("channels", []),
            }
        except SlackApiError as e:
            return {"ok": False, "error": str(e.response["error"])}

    def get_users(self, limit: int = 100) -> dict:
        """
        Get list of users in the workspace.

        Args:
            limit: Maximum number of users (default: 100, max: 200)

        Returns:
            dict: Slack API response with members array
        """
        try:
            response = self.client.users_list(limit=min(limit, 200))
            return {
                "ok": response["ok"],
                "members": response.get("members", []),
            }
        except SlackApiError as e:
            return {"ok": False, "error": str(e.response["error"])}

    def get_user_profile(self, user_id: str) -> dict:
        """
        Get detailed profile for a specific user.

        Args:
            user_id: User ID (e.g., U06MR0ZNFNF)

        Returns:
            dict: Slack API response with user profile
        """
        try:
            response = self.client.users_info(user=user_id)
            return {
                "ok": response["ok"],
                "user": response.get("user", {}),
            }
        except SlackApiError as e:
            return {"ok": False, "error": str(e.response["error"])}

    @staticmethod
    def parse_slack_url(url: str) -> dict:
        """
        Parse a Slack message URL to extract channel ID and timestamp.

        Args:
            url: Slack message URL
                 Format: https://workspace.slack.com/archives/CHANNEL_ID/pTIMESTAMP

        Returns:
            dict: Parsed components with channel_id and thread_ts

        Example:
            >>> SlackClient.parse_slack_url(
            ...     "https://different-ai.slack.com/archives/C08P9TT6Y9X/p1765463960604029"
            ... )
            {'channel_id': 'C08P9TT6Y9X', 'thread_ts': '1765463960.604029'}
        """
        # Pattern: https://workspace.slack.com/archives/CHANNEL_ID/pTIMESTAMP
        pattern = r"https://[^/]+\.slack\.com/archives/([A-Z0-9]+)/p(\d+)"
        match = re.match(pattern, url)

        if not match:
            return {"error": f"Invalid Slack URL format: {url}"}

        channel_id = match.group(1)
        raw_ts = match.group(2)

        # Convert timestamp: p1765463960604029 -> 1765463960.604029
        # Insert decimal point before last 6 digits
        if len(raw_ts) > 6:
            thread_ts = f"{raw_ts[:-6]}.{raw_ts[-6:]}"
        else:
            thread_ts = raw_ts

        return {
            "channel_id": channel_id,
            "thread_ts": thread_ts,
        }

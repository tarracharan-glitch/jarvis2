#!/usr/bin/env python3
"""
Slack message formatting validator.

Detects common Markdown patterns that won't work in Slack's mrkdwn format
and provides suggestions or auto-fixes.
"""

import re
import sys
from typing import Tuple, List


class FormattingIssue:
    def __init__(self, pattern: str, replacement: str, description: str, example: str):
        self.pattern = pattern
        self.replacement = replacement
        self.description = description
        self.example = example


# Common markdown -> mrkdwn issues
FORMATTING_ISSUES = [
    FormattingIssue(
        pattern=r'\[([^\]]+)\]\(([^)]+)\)',
        replacement=r'<\2|\1>',
        description="Markdown links [text](url) don't work in Slack",
        example="[CB-7624](https://notion.so/...) → <https://notion.so/...|CB-7624>"
    ),
    FormattingIssue(
        pattern=r'\*\*([^*]+)\*\*',
        replacement=r'*\1*',
        description="Double asterisks for bold don't work in Slack",
        example="**bold** → *bold*"
    ),
    FormattingIssue(
        pattern=r'~~([^~]+)~~',
        replacement=r'~\1~',
        description="Double tilde for strikethrough doesn't work in Slack",
        example="~~text~~ → ~text~"
    ),
]


def validate_message(text: str, auto_fix: bool = False) -> Tuple[str, List[str]]:
    """
    Validate Slack message formatting.

    Args:
        text: Message text to validate
        auto_fix: If True, automatically fix issues. If False, only warn.

    Returns:
        Tuple of (fixed_text, warnings)
        - fixed_text: Original text or auto-fixed text
        - warnings: List of warning messages
    """
    warnings = []
    fixed_text = text

    for issue in FORMATTING_ISSUES:
        matches = re.findall(issue.pattern, text)
        if matches:
            if auto_fix:
                fixed_text = re.sub(issue.pattern, issue.replacement, fixed_text)
                warnings.append(f"✓ Auto-fixed: {issue.description}")
                warnings.append(f"  Example: {issue.example}")
            else:
                warnings.append(f"⚠️  {issue.description}")
                warnings.append(f"  Found {len(matches)} instance(s)")
                warnings.append(f"  Fix: {issue.example}")

    return fixed_text, warnings


def print_validation_results(original: str, fixed: str, warnings: List[str], auto_fix: bool):
    """Print validation results to stderr."""
    if not warnings:
        return

    print("\n" + "=" * 60, file=sys.stderr)
    print("SLACK FORMATTING VALIDATION", file=sys.stderr)
    print("=" * 60, file=sys.stderr)

    for warning in warnings:
        print(warning, file=sys.stderr)

    if auto_fix and original != fixed:
        print("\n" + "-" * 60, file=sys.stderr)
        print("ORIGINAL:", file=sys.stderr)
        print(original, file=sys.stderr)
        print("\nAUTO-FIXED:", file=sys.stderr)
        print(fixed, file=sys.stderr)

    print("=" * 60 + "\n", file=sys.stderr)


if __name__ == "__main__":
    # Test the validator
    test_message = """
    Check [CB-7624](https://notion.so/ticket) for details.
    This is **important** and ~~not~~ urgent.
    """

    print("Testing validation (warnings only):")
    fixed, warnings = validate_message(test_message, auto_fix=False)
    print_validation_results(test_message, fixed, warnings, auto_fix=False)

    print("\nTesting validation (auto-fix):")
    fixed, warnings = validate_message(test_message, auto_fix=True)
    print_validation_results(test_message, fixed, warnings, auto_fix=True)

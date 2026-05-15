#!/bin/bash

# setup-daily-journal.sh
# Creates daily journal structure with weekly organization
# Usage: ./setup-daily-journal.sh [YYYY-MM-DD]
# If no date provided, uses today's date in IST

set -e

# Use provided date or default to today in IST
if [ -n "$1" ]; then
    TARGET_DATE="$1"
else
    TARGET_DATE=$(TZ=Asia/Kolkata date +"%Y-%m-%d")
fi

# Calculate date components in IST
# Use JARVIS_HOME if set, otherwise use script directory parent
JARVIS_HOME="${JARVIS_HOME:-$(cd "$(dirname "$0")/.." && pwd)}"
JOURNAL_BASE="${JARVIS_HOME}/journal"
WEEK_NUM=$(TZ=Asia/Kolkata date -d "$TARGET_DATE" +"%V")
DAY_OF_WEEK=$(TZ=Asia/Kolkata date -d "$TARGET_DATE" +"%u")
DAILY_FILENAME=$(TZ=Asia/Kolkata date -d "$TARGET_DATE" +"%d%b%Y").md

# Calculate Monday of the week (ISO week starts on Monday)
DAYS_SINCE_MONDAY=$((DAY_OF_WEEK - 1))
MONDAY_DATE=$(TZ=Asia/Kolkata date -d "$TARGET_DATE -$DAYS_SINCE_MONDAY days" +"%Y-%m-%d")
MONDAY_FORMATTED=$(TZ=Asia/Kolkata date -d "$MONDAY_DATE" +"%d%b%Y")

# Calculate Sunday of the week
DAYS_UNTIL_SUNDAY=$((7 - DAY_OF_WEEK))
SUNDAY_DATE=$(TZ=Asia/Kolkata date -d "$TARGET_DATE +$DAYS_UNTIL_SUNDAY days" +"%Y-%m-%d")
SUNDAY_FORMATTED=$(TZ=Asia/Kolkata date -d "$SUNDAY_DATE" +"%d%b%Y")

# Create weekly directory name
WEEK_DIR="week${WEEK_NUM}_${MONDAY_FORMATTED}-${SUNDAY_FORMATTED}"
WEEK_PATH="$JOURNAL_BASE/$WEEK_DIR"

# Create weekly directory if it doesn't exist
if [ ! -d "$WEEK_PATH" ]; then
    mkdir -p "$WEEK_PATH"
    echo "Created weekly directory: $WEEK_DIR"
else
    echo "Weekly directory exists: $WEEK_DIR"
fi

# Create weekly summary if it doesn't exist
WEEKLY_SUMMARY="$WEEK_PATH/weekly-summary.md"
if [ ! -f "$WEEKLY_SUMMARY" ]; then
    cat > "$WEEKLY_SUMMARY" << 'EOF'
# Weekly Summary

**Week**: ${WEEK_NUM}
**Period**: ${MONDAY_FORMATTED} - ${SUNDAY_FORMATTED}

## Overview
Brief summary of the week's focus and themes.

## Accomplishments
- Key achievements and completed tasks

## Challenges
- Obstacles encountered and how they were addressed

## Planning
- Priorities for the upcoming week
- Carry-over tasks
EOF
    # Expand variables in the weekly summary
    sed -i "s/\${WEEK_NUM}/$WEEK_NUM/g" "$WEEKLY_SUMMARY"
    sed -i "s/\${MONDAY_FORMATTED}/$MONDAY_FORMATTED/g" "$WEEKLY_SUMMARY"
    sed -i "s/\${SUNDAY_FORMATTED}/$SUNDAY_FORMATTED/g" "$WEEKLY_SUMMARY"
    echo "Created weekly summary: weekly-summary.md"
else
    echo "Weekly summary exists: weekly-summary.md"
fi

# Create daily journal if it doesn't exist
DAILY_PATH="$WEEK_PATH/$DAILY_FILENAME"
DAILY_DATE_FORMATTED=$(TZ=Asia/Kolkata date -d "$TARGET_DATE" +"%A, %B %d, %Y")

if [ ! -f "$DAILY_PATH" ]; then
    cat > "$DAILY_PATH" << EOF
# $DAILY_DATE_FORMATTED

## Daily Focus
Key priorities and intentions for the day.

## Work Tasks
**1. Task Name**
- [ ] 1.1 Subtask description **[Todo]**
  - Updates will be added here with timestamps

## Personal
- Personal activities and reminders

## Learnings
- New insights, knowledge, or discoveries

## Notes
- General observations and thoughts

## Reflection
End-of-day review and thoughts.
EOF
    echo "Created daily journal: $DAILY_FILENAME"
else
    echo "Daily journal exists: $DAILY_FILENAME"
fi

# Output the paths for easy access
echo ""
echo "Journal paths:"
echo "  Weekly: $WEEK_PATH"
echo "  Daily:  $DAILY_PATH"
echo ""
echo "Quick access:"
echo "  cd $WEEK_PATH"

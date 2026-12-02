#!/bin/bash
# Quick review of latest meeting summary

SUMMARY_DIR="/Users/eric/Projects/mido-meet-bot/output/summaries"

# Find most recent summary
LATEST=$(ls -t "$SUMMARY_DIR"/meeting-notes-*.md 2>/dev/null | head -1)

if [ -z "$LATEST" ]; then
    echo "❌ No summaries found"
    echo "   Run: meet-summarize"
    exit 1
fi

echo "📖 Latest summary: $(basename "$LATEST")"
echo ""
open "$LATEST"

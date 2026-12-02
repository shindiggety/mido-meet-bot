#!/bin/bash
# @raycast.schemaVersion 1
# @raycast.title Stop Meeting Recording
# @raycast.mode silent
# @raycast.packageName Mido Meet Bot
# @raycast.icon 🛑
# @raycast.needsConfirmation false
# @raycast.author Eric Stevens

REMOTE_URL="http://localhost:8473"

echo -e "## 🛑 Stopping Recording & Generating Summary\n"

# Stop recording
curl -s -X POST "$REMOTE_URL/stop" > /dev/null

# Generate summary
cd /Users/eric/Projects/mido-meet-bot
SUMMARY_OUTPUT=$(python3 scripts/summarize-meeting.py --latest 2>&1)

# Check if summary was created
LATEST_SUMMARY=$(ls -t /Users/eric/Projects/mido-meet-bot/output/meeting-notes-*.md 2>/dev/null | head -1)
if [[ -n "$LATEST_SUMMARY" ]]; then
  open "$LATEST_SUMMARY"
  echo "Recording stopped - reviewing now"
else
  echo "Recording stopped - reviewing now"
  echo ""
  echo "⚠️ No summary generated"
  echo "$SUMMARY_OUTPUT" | tail -5
fi

# Send notification
osascript -e 'display notification "Meeting summary ready for review" with title "Meeting Bot"'

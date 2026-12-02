#!/bin/bash

# Actual stop + summarize action - called by stop-recording.sh
# This runs in background and shows its own toast when done

REMOTE_URL="http://localhost:8473"

# Check if recording is active
STATUS=$(curl -s "$REMOTE_URL/status" 2>/dev/null)
if [[ ! "$STATUS" == *"recording"* ]]; then
  echo "No recordings in progress"
  exit 0
fi

# Stop recording
curl -s -X POST "$REMOTE_URL/stop" > /dev/null

# Show intermediate feedback
echo "Recording stopped - Creating summary"

# Generate summary
cd /Users/eric/Projects/mido-meet-bot
SUMMARY_OUTPUT=$(python3 scripts/summarize-meeting.py --latest 2>&1)

# Check if summary was created - get the MOST recent one
sleep 2  # Give summarizer time to write file
LATEST_SUMMARY=$(ls -t /Users/eric/Projects/mido-meet-bot/output/meeting-notes-*.md 2>/dev/null | head -1)
if [[ -n "$LATEST_SUMMARY" ]]; then
  open "$LATEST_SUMMARY"
else
  echo ""
  echo "⚠️ No summary generated"
  echo "$SUMMARY_OUTPUT" | tail -5
fi

# Send notification
osascript -e 'display notification "Meeting summary ready for review" with title "Meeting Bot"'

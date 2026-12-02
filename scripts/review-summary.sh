#!/bin/bash
# @raycast.schemaVersion 1
# @raycast.title Review Latest Summary
# @raycast.mode silent
# @raycast.packageName Meeting Bot
# @raycast.icon 📝
# @raycast.needsConfirmation false
# @raycast.author Eric Stevens

LATEST_SUMMARY=$(ls -t /Users/eric/Projects/mido-meet-bot/output/meeting-notes-*.md 2>/dev/null | head -1)
if [[ -n "$LATEST_SUMMARY" ]]; then
  open "$LATEST_SUMMARY"
  osascript -e 'display notification "Summary opened for review" with title "Meeting Bot"'
else
  osascript -e 'display notification "No summaries found" with title "Meeting Bot"'
fi

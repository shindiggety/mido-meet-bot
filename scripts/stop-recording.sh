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
echo "Recording stopped - reviewing now"

echo "\n📝 Generating AI summary..."

# Generate summary
cd /Users/eric/Projects/mido-meet-bot
SUMMARY_RESULT=$(python3 scripts/summarize-meeting.py --latest 2>&1)

# Open summary
LATEST_SUMMARY=$(ls -t /Users/eric/Projects/mido-meet-bot/output/summaries/*.md 2>/dev/null | head -1)
if [[ -n "$LATEST_SUMMARY" ]]; then
  open "$LATEST_SUMMARY"
  echo "✅ Summary opened in editor"
else
  echo "⚠️ No transcript found"
  echo "Grant permissions in System Settings:"
  echo "  • Privacy & Security → Screen Recording → Terminal (for system audio)"
  echo "  • Privacy & Security → Microphone → Terminal (if using mic)"
  echo "Then restart: bash scripts/hark-remote.sh stop && bash scripts/hark-remote.sh start"
  echo ""
  echo "Recording stopped - reviewing now"
fi

# Send notification
osascript -e 'display notification "Meeting summary ready for review" with title "Meeting Bot"'

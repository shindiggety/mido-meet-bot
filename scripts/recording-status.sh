#!/bin/bash
# @raycast.schemaVersion 1
# @raycast.title Meeting Status
# @raycast.mode fullOutput
# @raycast.packageName Meeting Bot
# @raycast.icon 📊
# @raycast.needsConfirmation false
# @raycast.author Eric Stevens

REMOTE_URL="http://localhost:8473"

echo "## 📊 Meeting Bot Status\n"

# Check service
SERVICE_STATUS=$(curl -s "$REMOTE_URL/status" 2>/dev/null)
if [[ "$SERVICE_STATUS" == *"running"* ]]; then
  echo "📡 **Remote Service:** ✅ Running"
else
  echo "📡 **Remote Service:** ❌ Stopped"
fi

# Check recording
if [[ "$SERVICE_STATUS" == *"recording"* ]]; then
  echo "🔴 **Recording:** ACTIVE"
else
  echo "⚪ **Recording:** Inactive"
fi

echo "\n### Recent Recordings\n"
ls -lt /Users/eric/Projects/mido-meet-bot/output/transcripts/meet_*.txt 2>/dev/null | head -5 | while read line; do
  FILENAME=$(basename $(echo "$line" | awk '{print $NF}'))
  SIZE=$(echo "$line" | awk '{print $5}')
  echo "- \`$FILENAME\` ($SIZE bytes)"
done

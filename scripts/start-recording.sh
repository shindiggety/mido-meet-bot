#!/bin/bash
# @raycast.schemaVersion 1
# @raycast.title Start Meeting Recording
# @raycast.mode silent
# @raycast.packageName Mido Meet Bot
# @raycast.icon 🎙️
# @raycast.needsConfirmation false
# @raycast.author Eric Stevens

REMOTE_URL="http://localhost:8473"
OUTPUT_DIR="/Users/eric/Projects/mido-meet-bot/output"

echo -e "## 🎙️ Starting Meeting Recording\n"

# Start service if needed
SERVICE_STATUS=$(curl -s "$REMOTE_URL/status" 2>/dev/null)
if [[ ! "$SERVICE_STATUS" == *"running"* ]]; then
  echo "📡 Starting remote control service..."
  /Users/eric/Projects/mido-meet-bot/scripts/hark-remote.sh start
  sleep 2
fi

# Generate timestamp
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
AUDIO_FILE="$OUTPUT_DIR/meet_$TIMESTAMP.m4a"
TRANSCRIPT_FILE="$OUTPUT_DIR/meet_$TIMESTAMP.txt"

# Start recording
RESPONSE=$(curl -s -X POST "$REMOTE_URL/start" \
  -H "Content-Type: application/json" \
  -d "{\"audio\":\"$AUDIO_FILE\",\"transcript\":\"$TRANSCRIPT_FILE\",\"system\":true,\"mic\":true,\"mix\":true}")

if [[ "$RESPONSE" == *"recording"* ]] || [[ "$RESPONSE" == *"state"* ]]; then
  echo ""
  echo "Audio: meet_$TIMESTAMP.m4a"
  echo "Transcript: meet_$TIMESTAMP.txt"
  echo ""
  echo "✅ Recording started - meet_$TIMESTAMP"
else
  echo "❌ Failed to start recording"
  echo "Response: $RESPONSE"
  exit 1
fi

# Send notification
osascript -e 'display notification "Meeting recording started" with title "Meeting Bot"'

#!/bin/bash

# Actual recording action - called by start-recording.sh
# This runs in background - no toast output (macOS shows mic icon in toolbar)

REMOTE_URL="http://localhost:8473"
OUTPUT_DIR="/Users/eric/Projects/mido-meet-bot/output"

# Start service if needed
SERVICE_STATUS=$(curl -s "$REMOTE_URL/status" 2>/dev/null)
if [[ ! "$SERVICE_STATUS" == *"running"* ]]; then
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
  -d "{\"audio\":\"$AUDIO_FILE\",\"transcript\":\"$TRANSCRIPT_FILE\",\"system\":true,\"mic\":false,\"mix\":true}")

if [[ "$RESPONSE" == *"recording"* ]] || [[ "$RESPONSE" == *"state"* ]]; then
  # No toast output - macOS shows mic icon in toolbar
  :
else
  echo "❌ Failed to start recording"
  echo "Response: $RESPONSE"
  exit 1
fi

# Send notification
osascript -e 'display notification "Meeting recording started" with title "Meeting Bot"'

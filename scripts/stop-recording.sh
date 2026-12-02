#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Stop Meeting Recording
# @raycast.mode silent
# @raycast.packageName Mido Meet Bot
# @raycast.icon 🛑
# @raycast.needsConfirmation false
# @raycast.author Eric Stevens

# Immediate feedback - shows FIRST
echo "🛑 Stopping recording..."

# Call the action script in background
nohup bash /Users/eric/Projects/mido-meet-bot/scripts/stop-recording-action.sh > /dev/null 2>&1 &

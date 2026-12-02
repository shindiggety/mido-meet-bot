#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Start Meeting Recording
# @raycast.mode silent
# @raycast.packageName Mido Meet Bot
# @raycast.icon 🎙️
# @raycast.needsConfirmation false
# @raycast.author Eric Stevens

# Immediate feedback - shows FIRST
echo "⏳ Recording starting..."

# Call the action script in background
nohup bash /Users/eric/Projects/mido-meet-bot/scripts/start-recording-action.sh > /dev/null 2>&1 &

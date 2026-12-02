#!/bin/bash
# Simple meeting control - direct curl commands
# Use with Raycast Custom Commands or Alfred

REMOTE_URL="http://localhost:8473"

case "$1" in
  start)
    # Start service if needed
    curl -s "$REMOTE_URL/status" | grep -q "running" || /Users/eric/Projects/mido-meet-bot/scripts/hark-remote.sh start
    sleep 1
    curl -s -X POST "$REMOTE_URL/start" -H "Content-Type: application/json" -d '{"system":true,"mic":true,"mix":true}'
    osascript -e 'display notification "Recording started" with title "Meeting Bot"'
    ;;
  stop)
    curl -s -X POST "$REMOTE_URL/stop"
    osascript -e 'display notification "Recording stopped" with title "Meeting Bot"'
    sleep 1
    cd /Users/eric/Projects/mido-meet-bot && python3 scripts/summarize-meeting.py --latest
    ;;
  status)
    curl -s "$REMOTE_URL/status"
    echo ""
    echo "Recent:"
    ls -t /Users/eric/Projects/mido-meet-bot/output/transcripts/meet_*.txt | head -3
    ;;
  *)
    echo "Usage: $0 {start|stop|status}"
    exit 1
    ;;
esac

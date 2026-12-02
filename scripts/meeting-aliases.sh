#!/bin/bash
# Quick aliases for meeting recording
# Add these to your ~/.zshrc or source this file

MEETING_BOT="/Users/eric/Projects/mido-meet-bot"
HARK="$MEETING_BOT/hark/.build/release/hark"
REMOTE_URL="http://localhost:8473"
OUTPUT_DIR="$MEETING_BOT/output/transcripts"

# Ensure output directory exists
mkdir -p "$OUTPUT_DIR"

# Start/Stop remote control service
alias hark-start-service="$MEETING_BOT/scripts/hark-remote.sh start"
alias hark-stop-service="$MEETING_BOT/scripts/hark-remote.sh stop"
alias hark-status="$MEETING_BOT/scripts/hark-remote.sh status"

# Start recording (requires service running)
alias meet-start='TIMESTAMP=$(date +%Y%m%d_%H%M%S) && curl -s -X POST '"$REMOTE_URL"'/start -H "Content-Type: application/json" -d "{\"system\":true,\"mix\":true,\"speakers\":true,\"diarize-engine\":\"offline\",\"model\":\"large-v3\",\"if-exists\":\"unique\",\"audio\":\"'"$OUTPUT_DIR"'/meet_$TIMESTAMP.m4a\",\"transcript\":\"'"$OUTPUT_DIR"'/meet_$TIMESTAMP.txt\"}" && echo "✓ Recording started: meet_$TIMESTAMP"'

# Stop recording
alias meet-stop='curl -s -X POST '"$REMOTE_URL"'/stop && echo "✓ Recording stopped"'

# Check recording status
alias meet-status='curl -s '"$REMOTE_URL"'/status | python3 -m json.tool'

# Quick one-liner to start service and begin recording
alias meet-go='hark-start-service && sleep 1 && meet-start'

# Show last transcript
alias meet-last='ls -t '"$MEETING_BOT"'/output/transcripts/meet_*.txt 2>/dev/null | head -1 | xargs cat'

# List recent recordings
alias meet-list='ls -lht '"$MEETING_BOT"'/output/transcripts/meet_*.txt 2>/dev/null | head -10'

# Summarize meeting with AI
alias meet-summarize='python3 '"$MEETING_BOT"'/scripts/summarize-meeting.py --latest'
alias meet-summary='python3 '"$MEETING_BOT"'/scripts/summarize-meeting.py'

# Stop recording and auto-generate+open summary
alias meet-wrap='"$MEETING_BOT"/scripts/meet-wrap.sh'
alias meet-done='"$MEETING_BOT"/scripts/meet-wrap.sh'

# Review latest summary (without regenerating)
alias meet-review='"$MEETING_BOT"/scripts/meet-review.sh'

echo "Meeting Bot aliases loaded:"
echo "  hark-start-service  - Start remote control daemon"
echo "  hark-stop-service   - Stop remote control daemon"
echo "  hark-status         - Check if service is running"
echo "  meet-start          - Start recording (service must be running)"
echo "  meet-stop           - Stop recording"
echo "  meet-status         - Show recording status"
echo "  meet-go             - Start service + begin recording (quick start)"
echo "  meet-last           - Show last transcript"
echo "  meet-list           - List recent recordings"
echo "  meet-summarize      - Summarize latest meeting with AI"
echo "  meet-summary        - Summarize specific transcript"
echo "  meet-wrap           - Stop recording + generate + open summary"
echo "  meet-done           - Alias for meet-wrap (natural workflow)"
echo "  meet-review         - Open latest summary (quick review)"

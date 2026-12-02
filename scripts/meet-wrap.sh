#!/bin/bash
# Stop recording, wait for transcript, generate summary, and open in editor

REMOTE_URL="http://localhost:8473"
MEETING_BOT="/Users/eric/Projects/mido-meet-bot"
OUTPUT_DIR="$MEETING_BOT/output/transcripts"
SUMMARY_DIR="$MEETING_BOT/output/summaries"

echo "🛑 Stopping recording..."
RESPONSE=$(curl -s -X POST "$REMOTE_URL/stop")

if echo "$RESPONSE" | grep -q "error"; then
    echo "❌ Failed to stop recording"
    echo "$RESPONSE"
    exit 1
fi

echo "✅ Recording stopped"
echo ""

# Find the transcript file (most recent .txt in output directory)
TRANSCRIPT=$(ls -t "$OUTPUT_DIR"/meet_*.txt 2>/dev/null | head -1)

if [ -z "$TRANSCRIPT" ]; then
    echo "❌ No transcript found"
    exit 1
fi

echo "📄 Transcript: $(basename "$TRANSCRIPT")"
echo "⏳ Waiting for transcription to complete..."

# Wait for transcript to stop growing (transcription in progress)
PREV_SIZE=0
for i in {1..60}; do
    if [ -f "$TRANSCRIPT" ]; then
        CURR_SIZE=$(stat -f%z "$TRANSCRIPT" 2>/dev/null || echo 0)
        if [ "$CURR_SIZE" -eq "$PREV_SIZE" ] && [ "$CURR_SIZE" -gt 0 ]; then
            echo "✅ Transcription complete (${CURR_SIZE} bytes)"
            break
        fi
        PREV_SIZE=$CURR_SIZE
    fi
    sleep 2
done

echo ""
echo "🧠 Generating AI summary..."
SUMMARY=$(python3 "$MEETING_BOT/scripts/summarize-meeting.py" "$TRANSCRIPT" 2>&1)

if echo "$SUMMARY" | grep -q "✅ Meeting notes saved"; then
    # Extract the summary file path
    SUMMARY_FILE=$(echo "$SUMMARY" | grep "Meeting notes saved" | sed 's/.*to: //')
    
    echo ""
    echo "✅ Summary generated!"
    echo "📖 Opening: $(basename "$SUMMARY_FILE")"
    echo ""
    
    # Open in default text editor (TextEdit, VS Code, or whatever is set)
    open "$SUMMARY_FILE"
    
    # Show quick preview
    echo "📋 Quick Summary:"
    grep -E "^## (Executive Summary|Key Decisions|Action Items|Open Questions)" -A 3 "$SUMMARY_FILE" | head -20
else
    echo "❌ Failed to generate summary"
    echo "$SUMMARY"
    exit 1
fi

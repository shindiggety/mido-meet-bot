#!/bin/bash
# @raycast.schemaVersion 1
# @raycast.title Meeting Bot Control
# @raycast.mode fullOutput
# @raycast.packageName Meeting Bot
# @raycast.icon 🎙️
# @raycast.argument1 { "type": "text", "placeholder": "Command", "defaultValue": "status" }
# @raycast.author Eric Stevens

COMMAND="${1:-status}"
REMOTE_URL="http://localhost:8473"
ALIAS_FILE="/Users/eric/Projects/mido-meet-bot/scripts/meeting-aliases.sh"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo "## 🎙️ Meeting Bot Control"
echo ""

case "$COMMAND" in
  start|go)
    echo -e "${BLUE}Starting meeting recording...${NC}\n"
    
    # Start remote service if not running
    SERVICE_STATUS=$(curl -s "$REMOTE_URL/status" 2>/dev/null)
    if [[ ! "$SERVICE_STATUS" == *"running"* ]]; then
      echo "📡 Starting remote control service..."
      /Users/eric/Projects/mido-meet-bot/scripts/hark-remote.sh start
      sleep 2
    fi
    
    # Start recording
    RESPONSE=$(curl -s -X POST "$REMOTE_URL/start" \
      -H "Content-Type: application/json" \
      -d '{"system":true,"mic":true,"mix":true}')
    
    if [[ "$RESPONSE" == *"started"* ]] || [[ "$RESPONSE" == *"Recording"* ]]; then
      echo -e "${GREEN}✅ Recording started!${NC}"
      echo ""
      echo "**File:** \`meet_$(date +%Y%m%d_%H%M%S).m4a\`"
      echo "**Transcript:** \`meet_$(date +%Y%m%d_%H%M%S).txt\`"
      echo ""
      echo "💡 Use \`stop\` command to end recording"
    else
      echo -e "${RED}❌ Failed to start recording${NC}"
      echo "Response: $RESPONSE"
    fi
    ;;
    
  stop|done|wrap)
    echo -e "${BLUE}Stopping meeting recording...${NC}\n"
    
    # Stop recording
    RESPONSE=$(curl -s -X POST "$REMOTE_URL/stop")
    
    if [[ "$RESPONSE" == *"stopped"* ]] || [[ "$RESPONSE" == *"Recording"* ]]; then
      echo -e "${GREEN}✅ Recording stopped!${NC}"
      echo ""
      
      # Find latest transcript
      LATEST=$(ls -t /Users/eric/Projects/mido-meet-bot/output/transcripts/meet_*.txt 2>/dev/null | head -1)
      if [[ -n "$LATEST" ]]; then
        FILENAME=$(basename "$LATEST")
        echo "**Transcript:** \`$FILENAME\`"
        echo ""
        echo "📝 Generating summary..."
        cd /Users/eric/Projects/mido-meet-bot
        python3 scripts/summarize-meeting.py --latest 2>&1 | tail -5
        echo ""
        echo "💡 Summary saved and opened in editor"
      fi
    else
      echo -e "${RED}❌ Failed to stop recording${NC}"
      echo "Response: $RESPONSE"
    fi
    ;;
    
  status)
    echo -e "${BLUE}Checking recording status...${NC}\n"
    
    # Check service
    SERVICE_STATUS=$(curl -s "$REMOTE_URL/status" 2>/dev/null)
    if [[ "$SERVICE_STATUS" == *"running"* ]]; then
      echo -e "📡 Remote Service: ${GREEN}Running${NC}"
    else
      echo -e "📡 Remote Service: ${RED}Stopped${NC}"
    fi
    
    # Check if recording
    if [[ "$SERVICE_STATUS" == *"recording"* ]]; then
      echo -e "🔴 Recording: ${RED}ACTIVE${NC}"
    else
      echo -e "⚪ Recording: ${YELLOW}Inactive${NC}"
    fi
    
    echo ""
    echo "### Recent Recordings"
    ls -lt /Users/eric/Projects/mido-meet-bot/output/transcripts/meet_*.txt 2>/dev/null | head -5 | while read line; do
      FILENAME=$(echo "$line" | awk '{print $NF}' | xargs basename)
      SIZE=$(echo "$line" | awk '{print $5}')
      echo "- \`$FILENAME\` ($SIZE bytes)"
    done
    ;;
    
  summarize|summary)
    echo -e "${BLUE}Generating AI summary...${NC}\n"
    cd /Users/eric/Projects/mido-meet-bot
    python3 scripts/summarize-meeting.py --latest 2>&1 | tail -10
    ;;
    
  review)
    echo -e "${BLUE}Opening latest summary for review...${NC}\n"
    LATEST_SUMMARY=$(ls -t /Users/eric/Projects/mido-meet-bot/output/summaries/*.md 2>/dev/null | head -1)
    if [[ -n "$LATEST_SUMMARY" ]]; then
      open "$LATEST_SUMMARY"
      echo "✅ Opened: $(basename "$LATEST_SUMMARY")"
    else
      echo -e "${RED}❌ No summaries found${NC}"
    fi
    ;;
    
  list)
    echo "### Recent Recordings\n"
    ls -lt /Users/eric/Projects/mido-meet-bot/output/transcripts/meet_*.txt 2>/dev/null | head -10 | while read line; do
      FILENAME=$(echo "$line" | awk '{print $NF}' | xargs basename)
      SIZE=$(echo "$line" | awk '{print $5}')
      DATE=$(echo "$line" | awk '{print $6, $7, $8}')
      echo "- **$FILENAME** - $DATE ($SIZE bytes)"
    done
    ;;
    
  help)
    echo "### 📖 Meeting Bot Commands"
    echo ""
    echo "| Command | Description |"
    echo "|---------|-------------|"
    echo "| \`start\` or \`go\` | Start recording (system + mic) |"
    echo "| \`stop\`, \`done\`, or \`wrap\` | Stop recording + generate summary |"
    echo "| \`status\` | Check recording status |"
    echo "| \`summarize\` or \`summary\` | Generate AI summary |"
    echo "| \`review\` | Open latest summary |"
    echo "| \`list\` | Show recent recordings |"
    echo "| \`help\` | Show this help |"
    echo ""
    echo "💡 **Tip:** Use Raycast's search to quickly run commands:"
    echo "- Type \`Meeting Bot Control start\`"
    echo "- Or use Raycast hotkey, type \`Meeting\`, select command"
    ;;
    
  *)
    echo -e "${RED}❌ Unknown command: $COMMAND${NC}"
    echo ""
    echo "Use \`help\` to see available commands"
    exit 1
    ;;
esac

# Mido Meet Bot 🎙️

**macOS meeting transcription and AI summarization with Raycast integration**

Record, transcribe, and summarize your meetings with speaker diarization - all controlled from Raycast without opening Terminal.

## Features

- 🎙️ **System + Microphone Audio** - Capture both your computer audio and your voice
- 👥 **Speaker Diarization** - Automatically identify different speakers using Whisper large-v3
- 🤖 **AI Summarization** - Extract decisions, action items, and questions with local LLM (Ollama)
- ⌨️ **Raycast Integration** - Start/stop recordings with keyboard shortcuts, no Terminal needed
- 🔒 **Privacy-First** - All processing happens locally on your Mac
- 📁 **Organized Output** - Timestamped transcripts and summaries in dedicated folders

## Requirements

- macOS 13+ (Ventura or later)
- [Raycast](https://www.raycast.com/) (for keyboard control)
- [Hark](https://github.com/PhantomYdn/hark) (Swift audio capture)
- [Ollama](https://ollama.ai/) (local AI for summarization)
- Xcode Command Line Tools (for Swift compiler)

## Quick Start

### 1. Install Dependencies

```bash
# Install Hark (audio capture)
git clone https://github.com/PhantomYdn/hark.git
cd hark
swift build -c release

# Install Whisper CPP (transcription)
brew install whisper-cpp

# Install Ollama (AI summarization)
brew install ollama
ollama pull llama3.1:latest
```

### 2. Configure

Edit `config.json` to set your preferences:
- Whisper model path (default: `large-v3` for best accuracy)
- Ollama model (default: `llama3.1:latest`)
- Output directories

### 3. Set Up Raycast

1. Open Raycast → Settings → Extensions → Script Commands
2. Add folder: `~/Projects/mido-meet-bot/scripts`
3. Assign hotkeys to commands (recommended):
   - **Start Meeting Recording**: `⌥⌘M`
   - **Stop Meeting Recording**: `⌥⌘S`
   - **Review Summary**: `⌥⌘R`

### 4. Grant Permissions

macOS will prompt for:
- **Microphone** access (for voice capture)
- **Screen Recording** access (for system audio capture)

## Usage

### Start Recording
Press your hotkey or search "Start Meeting Recording" in Raycast. You'll see a floating toast notification confirming recording has started.

### Stop & Summarize
Press your stop hotkey or search "Stop Meeting Recording". The recording stops, AI generates a summary, and it opens in your default editor.

### Output Files
- **Transcripts**: `output/transcripts/meet_YYYYMMDD_HHMMSS.txt`
- **Audio**: `output/transcripts/meet_YYYYMMDD.m4a`
- **Summaries**: `output/summaries/meeting-notes-YYYYMMDD_HHMMSS.md`

## Commands

| Command | Description | Raycast Mode |
|---------|-------------|--------------|
| `start-recording.sh` | Start system + mic recording | Silent (toast) |
| `stop-recording.sh` | Stop recording + generate AI summary | Silent (toast) |
| `recording-status.sh` | Check if recording is active | Full Output |
| `review-summary.sh` | Open latest summary | Silent |
| `meeting-menu.sh` | Interactive menu with arguments | Full Output |

## Architecture

```
┌─────────────┐     ┌──────────────┐     ┌─────────────┐
│   Raycast   │────▶│  Hark Remote │────▶│   Whisper   │
│  (Hotkeys)  │     │   (Port 8473)│     │  (Diarrize) │
└─────────────┘     └──────────────┘     └─────────────┘
                           │
                           ▼
                    ┌──────────────┐     ┌─────────────┐
                    │  M4A Audio   │────▶│   Ollama    │
                    │   + TXT      │     │ (Summarize) │
                    └──────────────┘     └─────────────┘
```

## Configuration

### Audio Sources
By default, records both system audio and microphone. To change:

**System audio only:**
```bash
# Edit start-recording.sh, change:
"system":true,"mic":true,"mix":true
# To:
"system":true,"mix":true
```

**Microphone only:**
```bash
# Change to:
"mic":true
```

### AI Model
Edit `summarize-meeting.py` to use a different Ollama model:
```python
model = "llama3.1:latest"  # or "mistral", "gemma2", etc.
```

## Troubleshooting

### "No Whisper engine found"
```bash
brew install whisper-cpp
```

### "Microphone access denied"
```bash
tccutil reset Microphone
# Then grant permission in System Settings → Privacy & Security
```

### "Captured only silence"
Grant **Screen Recording** permission in System Settings → Privacy & Security → Screen Recording

### Raycast scripts not appearing
1. Check metadata has `# @raycast.schemaVersion 1`
2. Ensure scripts are executable: `chmod +x *.sh`
3. In Raycast: Search "Reload Script Commands"
4. Restart Raycast if needed

## Project Structure

```
mido-meet-bot/
├── README.md
├── LICENSE
├── scripts/
│   ├── start-recording.sh      # Raycast: Start recording
│   ├── stop-recording.sh       # Raycast: Stop + summarize
│   ├── recording-status.sh     # Raycast: Check status
│   ├── review-summary.sh       # Raycast: Open latest
│   ├── meeting-menu.sh         # Raycast: Interactive menu
│   ├── hark-remote.sh          # Service manager
│   ├── meet-quick.sh           # Terminal wrapper
│   ├── meet-wrap.sh            # Stop + summarize workflow
│   ├── meet-review.sh          # Quick review
│   ├── meeting-aliases.sh      # Terminal aliases
│   └── summarize-meeting.py    # AI summarization
├── config/
│   └── summarizer-config.json  # AI settings
└── output/
    ├── transcripts/            # Audio + transcript files
    └── summaries/              # AI-generated markdown
```

## License

MIT License - See [LICENSE](LICENSE) file

## Author

Eric Stevens ([@shindiggety](https://github.com/shindiggety))

A privacy-first meeting assistant for macOS - record prospect meetings, extract action items, and stay organized.

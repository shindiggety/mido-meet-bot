# GitHub Setup Instructions

## Option 1: Manual (Recommended)

1. **Create Repository on GitHub:**
   - Go to https://github.com/new
   - Repository name: `mido-meet-bot`
   - Description: "macOS meeting transcription and AI summarization with Raycast integration"
   - Keep it **Public**
   - **DO NOT** initialize with README, .gitignore, or license (we already have these)
   - Click "Create repository"

2. **Push to GitHub:**
   ```bash
   cd ~/Projects/mido-meet-bot
   ./push-to-github.sh
   ```

   Or manually:
   ```bash
   cd ~/Projects/mido-meet-bot
   git remote add origin git@github.com:shindiggety/mido-meet-bot.git
   git branch -M main
   git push -u origin main
   ```

## Option 2: Using GitHub CLI

If you have GitHub CLI authenticated:

```bash
cd ~/Projects/mido-meet-bot
gh repo create shindiggety/mido-meet-bot --public --source=. --remote=origin --push
```

If not authenticated:
```bash
gh auth login
# Follow prompts to authenticate
gh repo create shindiggety/mido-meet-bot --public --source=. --remote=origin --push
```

## After Pushing

1. Go to https://github.com/shindiggety/mido-meet-bot
2. Verify all files are there:
   - ✅ README.md
   - ✅ LICENSE
   - ✅ .gitignore
   - ✅ scripts/ directory
   - ✅ config/ directory

3. Share the link! 🎉

## Repository URL

Once created: **https://github.com/shindiggety/mido-meet-bot**

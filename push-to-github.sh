#!/bin/bash
# Run this after creating the GitHub repository

REPO_URL="git@github.com:shindiggety/mido-meet-bot.git"

cd ~/Projects/mido-meet-bot

# Add remote
git remote add origin $REPO_URL

# Push to GitHub
git branch -M main
git push -u origin main

echo "✅ Pushed to GitHub!"
echo "Repository: https://github.com/shindiggety/mido-meet-bot"

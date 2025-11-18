#!/usr/bin/env bash
notify-send "Cleaning!"

# Kill non-essential heavy processes
pkill -f steamwebhelper && pkill steam
pkill zen-bin
pkill chromium
pkill -f teams-for-linux
pkill -f vesktop
pkill postman
pkill Telegram
pkill -f claude-container
pkill -f ghostty
pkill dbeaver
docker stop $(docker ps -aq)

pkill -f mason
pkill -f tsserver


# Clear system caches (no sudo needed)
sync
echo "Caches synced"

notify-send "All clean"

#!/usr/bin/env bash
notify-send "Freshen" "Starting..."

pkill -f steamwebhelper && pkill steam
pkill zen-bin
pkill chromium
pkill -f teams-for-linux
pkill -f vesktop
pkill postman
pkill Telegram
pkill ghostty
pkill -f claude-container

notify-send "Freshen" "Processes killed"

# sync && sudo sh -c 'echo 3 > /proc/sys/vm/drop_caches'
# sudo systemctl restart docker

notify-send "Freshen" "Caches cleared, docker restarted"

hyprctl dispatch exec "[workspace 2 silent] ghostty"
hyprctl dispatch exec "[workspace 3 silent] claude-container"
hyprctl dispatch exec "[workspace 4 silent] zen-browser"
hyprctl dispatch exec "[workspace 10 silent] vesktop"
hyprctl dispatch exec "[workspace 10 silent] Telegram"

notify-send "Freshen" "Done"

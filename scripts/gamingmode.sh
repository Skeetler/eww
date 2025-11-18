#!/usr/bin/env bash
pkill -f steamwebhelper && pkill steam
pkill zen-bin
pkill chromium
pkill -f teams-for-linux
pkill -f vesktop
pkill postman
pkill Telegram
pkill ghostty
pkill -f claude-container

hyprctl dispatch exec "[workspace 1 silent] steam"
hyprctl dispatch exec "[workspace 2 silent] vesktop"
hyprctl dispatch exec "[workspace 2 silent] Telegram"

notify-send "GAMING MODE ACTIVATED"

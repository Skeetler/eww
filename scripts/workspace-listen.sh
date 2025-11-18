#!/usr/bin/env bash

# Output current workspace immediately
hyprctl activeworkspace -j | jq -r '.id'

# Listen to Hyprland events and output workspace ID on every change
socat -u UNIX-CONNECT:$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.socket2.sock - | while read -r line; do
    if [[ "$line" == workspace* ]] || [[ "$line" == focusedmon* ]]; then
        hyprctl activeworkspace -j | jq -r '.id'
    fi
done

Eww + Hyprland Configuration Documentation
Project Overview
A modular Eww widget system for Hyprland on Arch Linux with workspace-aware widgets, real-time network monitoring, and automated speed testing.
Directory Structure
~/.config/eww/
├── eww.yuck          # Main configuration file
├── eww.scss          # Global styles
├── widgets/          # Individual widget modules
│   ├── clock.yuck    # Clock display widget
│   ├── network.yuck  # Network status & speed widget
│   └── ram.yuck      # RAM usage monitor
├── styles/           # Per-widget styling
│   ├── clock.scss
│   ├── network.scss
│   └── ram.scss
└── scripts/          # Helper scripts
    ├── netspeed.sh   # Real-time network speed calculator
    └── speedtest.sh  # Automated speedtest runner

~/.config/systemd/user/
├── speedtest.service # Systemd service for speedtest
└── speedtest.timer   # Timer to run speedtest every 2 hours

~/.config/hypr/
└── hyprland.conf     # Window rules and keybinds
Key Features Implemented
1. Modular Widget System
eww.yuck: Defines windows and includes widget modules. Contains global workspace polling that all widgets use.
widgets/*.yuck: Each widget is self-contained with its own logic and polls
styles/*.scss: Separated styling for maintainability
Global CSS reset: * { all: unset; } prevents GTK white backgrounds
2. Workspace-Aware Widgets
All widgets use :visible {current_workspace == "1"} to only show on workspace 1
Global workspace detection via Hyprland IPC: polls hyprctl monitors every 200ms
Widgets automatically hide/show when switching workspaces
3. Network Monitoring
Connection status: Checks routing table with ip route get 1
Real-time speed: scripts/netspeed.sh calculates download speed by reading /sys/class/net/*/statistics/rx_bytes twice with 1-second interval
Speedtest integration: Shows last speedtest result from cache file
4. Automated Speedtest System
speedtest.sh: Runs Ookla speedtest CLI and saves results to ~/.cache/speedtest-result
systemd timer: Runs speedtest 5 minutes after boot, then every 2 hours
Cache format: First line contains speed, second line contains timestamp
Widget polling: Reads cache file every 60 seconds to update display
5. RAM Monitoring
Uses free command to get memory usage
Displays as percentage with progress bar overlay
Text overlaid on progress bar using overlay widget
Critical Fixes Applied
Window Transparency
Issue: Widgets showed white boxes on other workspaces
Solution: Added * { all: unset; } to remove GTK default backgrounds
Hyprland layer rule: layerrule = ignorezero, gtk-layer-shell for proper transparency
Tooltip Support
Issue: Tooltips didn't work with windowtype "dock"
Solution: Changed to windowtype "normal" with :wm-ignore false
Dependency: Installed gtk-layer-shell package for Wayland support
Note: Cannot use defpoll variables in tooltips (known eww bug)
Workspace Switching
Initial attempt: Window rules didn't work properly
Working solution: Using :visible property with workspace detection
Fallback: Created workspace-handler.sh (not needed with visibility working)
System Integration
Package Dependencies
ookla-speedtest-bin (AUR) - Official Ookla speedtest CLI
gtk-layer-shell - Required for tooltips on Wayland
jq - JSON parsing for Hyprland IPC
Standard tools: awk, grep, bc, free
Startup Configuration
Manual start: eww daemon && eww open clock network ram
Systemd timer: systemctl --user enable --now speedtest.timer
Hyprland exec: Can add to Hyprland config for auto-start
File Permissions
All scripts in ~/.config/eww/scripts/ must be executable (chmod +x)
Systemd user services owned by user, not root
Cache file at ~/.cache/speedtest-result auto-created by script
Current Status
Working Features
✅ Modular widget architecture
✅ Workspace-specific visibility
✅ Real-time network speed monitoring
✅ Automated speedtest with systemd timer
✅ RAM usage with progress bar
✅ Clock with seconds
✅ Proper transparency on all workspaces
✅ Tooltips (with windowtype "normal")
Known Limitations
Tooltips require windowtype "normal" instead of "dock"
Cannot use defpoll variables in tooltip text (eww bug)
Widgets need manual positioning (no auto-layout)
Usage Commands
Widget Management
Start: eww daemon && eww open clock network ram
Reload config: eww reload
Close all: eww kill
Debug: eww open <widget> --debug
Check logs: eww logs
Speedtest Management
Run manually: ~/.config/eww/scripts/speedtest.sh
Check timer: systemctl --user status speedtest.timer
View next run: systemctl --user list-timers
Check result: cat ~/.cache/speedtest-result
Workspace Verification
Current workspace: hyprctl monitors -j | jq '.[0].activeWorkspace.id'
Widget visibility: Check if widgets hide/show when switching workspaces


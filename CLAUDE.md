# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is an Eww (ElKowar's Wacky Widgets) configuration for Hyprland window manager on Arch Linux. It provides a modular widget system with real-time system monitoring, network speed tracking, workspace monitoring, and custom mode-switching utilities.

## Architecture

### Core Files
- `eww.yuck`: Main configuration defining all windows and global polls (workspace detection, network status)
- `eww.scss`: Global styles with CSS reset and shared widget styling
- `config.json`: Runtime configuration for widget behavior (e.g., procmon sort order)
- `start.sh`: Launches eww daemon and opens all widgets

### Modular Widget System
Each widget is self-contained with three files:
- `widgets/*.yuck`: Widget logic and structure
- `styles/*.scss`: Widget-specific styling (imported by `eww.scss`)
- `scripts/*.sh`: Helper scripts for data fetching (when needed)

**Current Widgets:**
- **clock**: Time display with seconds
- **network**: Connection status, real-time speed, speedtest results
- **ram**: Memory usage with progress bar overlay
- **procmon**: Process monitor with sortable CPU/RAM columns, filters system processes
- **modeswitch**: Quick action buttons (clear, freshen, gaming mode, suspend)
- **wsmonitor**: Visual workspace indicator with active application tooltips

### Widget Architecture Pattern
Windows are positioned absolutely using `geometry` with pixel coordinates and anchors. All widgets use `windowtype "dock"` and `stacking "bg"` for desktop integration.

### Global State Management
- **Workspace detection**: Global `current_workspace` poll (200ms) in `eww.yuck` used by all widgets
- **Configuration persistence**: `config.json` stores runtime settings, modified via `jq` in widget onclick handlers
- **Cache files**: Scripts use `~/.cache/` for persistent data (e.g., speedtest results)

## Common Commands

### Widget Management
```bash
# Start all widgets
./start.sh
# or manually:
eww daemon && eww open-many clock network ram procmon modeswitch wsmonitor

# Reload configuration after editing
eww reload

# Close all widgets
eww kill

# Debug specific widget
eww open <widget-name> --debug

# View logs
eww logs

# List open windows
eww windows
```

### Development Workflow
```bash
# After editing .yuck or .scss files
eww reload

# After editing scripts
chmod +x scripts/*.sh  # ensure executable
eww reload             # reload to re-run polls

# Test individual scripts
bash scripts/procmon.sh
bash scripts/wsmonitor.sh

# Monitor Hyprland IPC (for workspace/client detection)
hyprctl monitors -j
hyprctl clients -j
hyprctl activeworkspace -j
```

## Key Technical Details

### Workspace Integration
- Widgets integrate with Hyprland via `hyprctl` IPC commands
- Workspace detection: `hyprctl monitors -j | jq '.[0].activeWorkspace.id'`
- Client tracking: `hyprctl clients -j` for workspace-application mapping
- Window launching: `hyprctl dispatch exec "[workspace N silent] <app>"`

### Process Monitor Logic
- Reads from `ps -eo uid=,comm=,%cpu=,rss=`
- Groups by process name, aggregates CPU/RAM usage
- Filters system processes (UID < 1000 or matching regex pattern in `/scripts/procmon.sh:13`)
- Sorts by CPU or RAM based on `config.json` setting
- Updates every 5 seconds

### Workspace Monitor Logic
- Queries `hyprctl clients -j` for window list with PIDs and workspace IDs
- Maps PIDs to process names via `ps -p $pid -o comm=`
- Displays 10 workspace indicators with tooltips showing active applications
- Updates every 2 seconds

### Mode Switch Scripts
Three utility scripts invoked by buttons:
- **clear.sh**: Kills heavy processes (browsers, dev tools, Docker containers)
- **freshen.sh**: Restarts desktop environment by killing processes then relaunching on specific workspaces
- **gamingmode.sh**: Minimal environment - kills apps except Steam, Discord, Telegram

### Styling System
- Global CSS reset: `* { all: unset; }` prevents GTK defaults
- Catppuccin-inspired color scheme (rgba backgrounds, #cdd6f4 text)
- Shared classes: `.widget-box`, `.standard-button`, `.regular-text`
- Font: JetBrainsMono NF (Nerd Font)

### Critical Configuration Notes
- **Transparency**: Requires Hyprland `layerrule = ignorezero, gtk-layer-shell`
- **Tooltips**: Work with `windowtype "normal"` (not with "dock") and `:wm-ignore false`
- **Script permissions**: All scripts must be executable (`chmod +x scripts/*.sh`)
- **Dependencies**: gtk-layer-shell, jq, awk, bc, hyprctl, ps, notify-send

## Adding New Widgets

1. Create `widgets/newwidget.yuck` with widget definition
2. Create `styles/newwidget.scss` with styling
3. Add `@import "./styles/newwidget.scss";` to `eww.scss`
4. Add `(include "./widgets/newwidget.yuck")` to `eww.yuck`
5. Define window in `eww.yuck` with geometry and stacking
6. Add to `start.sh` open-many command
7. If data fetching needed, create executable `scripts/newwidget.sh`

## Debugging Tips

- Check logs: `eww logs` for errors
- Test polls: Run defpoll commands directly in shell to verify output
- Verify JSON: Pipe script output through `jq` to validate structure
- Test IPC: Run `hyprctl` commands manually to check Hyprland state
- Notifications: Scripts use `notify-send` for user feedback during operations

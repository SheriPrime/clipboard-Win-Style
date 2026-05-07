#!/bin/bash
# gnome-clipboard-hotkey-daemon.sh
# Alternative: Global hotkey listener for GNOME using ydotool
# Use this if GNOME Settings keybindings don't work or you want system-wide monitoring
#
# This script runs in background and listens for Super+V globally,
# then launches the clipboard manager.
#
# Install: cp gnome-clipboard-hotkey-daemon.sh ~/.local/bin/
# Create systemd service file pointing to this script

set -e

# ============================================================================
# CONFIGURATION
# ============================================================================

# The key combination to listen for (ydotool syntax)
# Super = 125, V = 47
LISTEN_KEYS="125 47"  # Super + V

# The command to run when keys are pressed
COMMAND="~/.local/bin/clipboard-select"

# Expand tilde in command
COMMAND="${COMMAND/\~/$HOME}"

# Log file
LOG_FILE="$HOME/.local/share/clipboard-gnome-hotkey.log"

# ============================================================================
# SETUP
# ============================================================================

mkdir -p "$(dirname "$LOG_FILE")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

on_error() {
    log "ERROR: $1"
    echo "Error: $1" >&2
}

on_exit() {
    log "Hotkey daemon stopped"
}

trap on_exit EXIT

log "GNOME Wayland Clipboard Hotkey Daemon started"

# ============================================================================
# VERIFICATION
# ============================================================================

# Check if ydotool is available
if ! command -v ydotool &>/dev/null; then
    on_error "ydotool not found. Install with: sudo pacman -S ydotool"
    exit 1
fi

# Check if /dev/uinput is accessible
if [ ! -r /dev/input/event* ] 2>/dev/null; then
    on_error "Cannot read /dev/input/event*. Check group membership: groups | grep input"
    exit 1
fi

# Check if the command script exists
if [ ! -x "$COMMAND" ]; then
    on_error "Command not found or not executable: $COMMAND"
    exit 1
fi

log "Configuration: LISTEN_KEYS=$LISTEN_KEYS, COMMAND=$COMMAND"

# ============================================================================
# MAIN LOOP - Monitor for key presses
# ============================================================================

# This uses ydotool to monitor all key events globally
# When it detects Super (125) + V (47), it runs the clipboard selector

log "Starting key monitoring loop..."

# Alternative implementation using ydotool key-seq listener
# This requires ydotool 1.0+
if ydotool --help 2>&1 | grep -q "key-seq"; then
    # Modern ydotool with key-seq
    while true; do
        # Monitor for Super+V key sequence
        if ydotool key-seq 125 47 --delay 100; then
            log "Super+V pressed - launching clipboard selector"
            
            # Run the command
            # Use nohup to disconnect from terminal
            nohup "$COMMAND" >/dev/null 2>&1 &
            
            # Small delay to prevent repeated triggers
            sleep 0.2
        fi
    done
else
    on_error "ydotool key-seq not supported. Install newer ydotool: sudo pacman -S ydotool"
    exit 1
fi

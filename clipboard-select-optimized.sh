#!/bin/bash
# clipboard-select - Production version
# Copy to: ~/.local/bin/clipboard-select
# Triggered by: Super+V hotkey

set -o pipefail

# ============================================================================
# CONFIGURATION
# ============================================================================

# Launcher to use (wofi, fuzzel, dmenu)
LAUNCHER="${LAUNCHER:-wofi}"

# Number of history items to show
HISTORY_COUNT=50

# History database location
CLIPBOARD_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/cliphist"

# Paste method: auto, xdotool, ydotool, manual
PASTE_METHOD="auto"

# ============================================================================
# SETUP
# ============================================================================

# Exit on error
on_error() {
    notify-send "Clipboard Error" "$1" -u critical 2>/dev/null || echo "Error: $1" >&2
    exit 1
}

# Check dependencies
check_dependencies() {
    if ! command -v cliphist &>/dev/null; then
        on_error "cliphist not found. Install: sudo pacman -S cliphist"
    fi
    
    if ! command -v "$LAUNCHER" &>/dev/null; then
        # Try alternatives
        if command -v fuzzel &>/dev/null; then
            LAUNCHER="fuzzel"
        elif command -v wofi &>/dev/null; then
            LAUNCHER="wofi"
        else
            on_error "No launcher found. Install wofi or fuzzel."
        fi
    fi
}

# Get paste method (priority order)
get_paste_method() {
    if [ "$PASTE_METHOD" = "auto" ]; then
        if command -v xdotool &>/dev/null; then
            echo "xdotool"
        elif command -v ydotool &>/dev/null; then
            echo "ydotool"
        else
            echo "manual"
        fi
    else
        echo "$PASTE_METHOD"
    fi
}

# Show menu using wofi
show_menu_wofi() {
    cliphist list | head -n "$HISTORY_COUNT" | \
        wofi --show=dmenu \
             --prompt="Clipboard" \
             --lines=20 \
             --width=600 \
             --height=400 \
             --insensitive \
             --sort=default
}

# Show menu using fuzzel
show_menu_fuzzel() {
    cliphist list | head -n "$HISTORY_COUNT" | \
        while IFS= read -r item; do
            cliphist decode <<< "$item"
        done | \
        fuzzel --dmenu --prompt="Clipboard: "
}

# Show menu (auto-detect launcher)
show_menu() {
    case "$LAUNCHER" in
        fuzzel)
            show_menu_fuzzel
            ;;
        wofi|dmenu|*)
            show_menu_wofi
            ;;
    esac
}

# Find and encode the selected item from cliphist
find_encoded_item() {
    local selected="$1"
    local found_encoding=""
    
    # Search for matching item in cliphist
    while IFS= read -r item; do
        local decoded
        decoded=$(cliphist decode <<< "$item" 2>/dev/null)
        if [ "$decoded" = "$selected" ]; then
            found_encoding="$item"
            break
        fi
    done < <(cliphist list)
    
    echo "$found_encoding"
}

# Paste selected item
paste_item() {
    local method="$1"
    
    case "$method" in
        xdotool)
            xdotool key ctrl+v 2>/dev/null && return 0
            ;;
        ydotool)
            ydotool key ctrl+v 2>/dev/null && return 0
            ;;
        manual)
            notify-send "Clipboard" "Item copied. Press Ctrl+V to paste." -t 2000 2>/dev/null
            return 0
            ;;
    esac
    
    return 1
}

# Main flow
main() {
    # Check if dependencies are available
    check_dependencies
    
    # Get paste method
    paste_method=$(get_paste_method)
    
    # Show menu and get selection
    local selected
    selected=$(show_menu)
    
    if [ -z "$selected" ]; then
        # User cancelled
        exit 0
    fi
    
    # Find the encoded version of the selection
    local encoded
    encoded=$(find_encoded_item "$selected")
    
    if [ -z "$encoded" ]; then
        on_error "Item not found in history"
    fi
    
    # Decode and copy to clipboard
    cliphist decode <<< "$encoded" | wl-copy
    
    # Small delay to ensure clipboard is set
    sleep 0.05
    
    # Attempt to paste
    if ! paste_item "$paste_method"; then
        notify-send "Clipboard" "Item copied. Press Ctrl+V to paste." -t 2000 2>/dev/null || true
    fi
}

# ============================================================================
# ENTRY POINT
# ============================================================================

main "$@"
exit 0

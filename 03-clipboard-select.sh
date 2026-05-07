#!/bin/bash
# 03-clipboard-select.sh - Show clipboard history menu and paste selected item
# This is the main script that runs when you press Super+V
# Shows a wofi/fuzzel menu with clipboard history

set -e

# Configuration
LAUNCHER="${LAUNCHER:-wofi}"  # Can override with fuzzel
HISTORY_COUNT=50            # Number of items to show
CLIPBOARD_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/cliphist"

# Ensure we have cliphist
if ! command -v cliphist &> /dev/null; then
    notify-send "Error" "cliphist not installed. Install with: sudo pacman -S cliphist" -u critical
    exit 1
fi

# Ensure we have a launcher
if ! command -v "$LAUNCHER" &> /dev/null; then
    if command -v fuzzel &> /dev/null; then
        LAUNCHER="fuzzel"
    elif command -v dmenu &> /dev/null; then
        LAUNCHER="dmenu"
    else
        notify-send "Error" "No launcher found. Install wofi or fuzzel." -u critical
        exit 1
    fi
fi

# Function to format clipboard entries for display
format_entry() {
    local entry="$1"
    # Decode the entry (cliphist stores as base64)
    local decoded=$(cliphist decode <<< "$entry")
    
    # Limit display length
    if [ ${#decoded} -gt 100 ]; then
        echo "${decoded:0:97}..."
    else
        echo "$decoded"
    fi
}

# Function to handle selection
handle_selection() {
    local selected="$1"
    
    if [ -z "$selected" ]; then
        # User cancelled
        exit 0
    fi
    
    # Decode and copy to clipboard
    echo "$selected" | cliphist decode | wl-copy
    
    # Try to paste (different strategies for different apps)
    paste_item
}

# Function to paste the clipboard content
paste_item() {
    # Strategy 1: Use xdotool to send Ctrl+V (most reliable)
    if command -v xdotool &> /dev/null; then
        xdotool key ctrl+v
        return 0
    fi
    
    # Strategy 2: Use ydotool if available
    if command -v ydotool &> /dev/null; then
        ydotool key ctrl+v
        return 0
    fi
    
    # If no paste strategy available, just copy to clipboard and notify
    notify-send "Clipboard" "Item copied to clipboard. Press Ctrl+V to paste." -t 2000
}

# Main menu logic
show_menu() {
    # Get clipboard history with formatting
    local menu_items
    if command -v fuzzel &> /dev/null && [ "$LAUNCHER" = "fuzzel" ]; then
        # Fuzzel mode - simpler input/output
        menu_items=$(cliphist list | \
            while IFS= read -r line; do
                echo "$line" | cliphist decode
            done | \
            head -n "$HISTORY_COUNT" | \
            fuzzel --dmenu)
    else
        # Wofi mode - more complex but feature-rich
        menu_items=$(cliphist list | head -n "$HISTORY_COUNT" | \
            wofi --show=dmenu --prompt="Clipboard History" \
                 --lines=15 --width=600 --height=400 \
                 --insensitive --sort=default \
                 --allow-images)
    fi
    
    if [ -n "$menu_items" ]; then
        # Get the base64 entry from selected text
        local selected_encoded=$(cliphist list | \
            while IFS= read -r line; do
                decoded=$(echo "$line" | cliphist decode)
                if [ "$decoded" = "$menu_items" ]; then
                    echo "$line"
                    break
                fi
            done)
        
        handle_selection "$selected_encoded"
    fi
}

# Simple version using cliphist directly with wofi
# This is more reliable than trying to parse formatting
simple_menu() {
    local selection=$(cliphist list | head -n "$HISTORY_COUNT" | \
        while IFS= read -r item; do
            cliphist decode <<< "$item"
        done | \
        wofi --show=dmenu --prompt="Clipboard" --lines=20 --insensitive)
    
    if [ -n "$selection" ]; then
        # Re-encode the selection
        echo "$selection" | wl-copy
        
        # Small delay to ensure clipboard is set
        sleep 0.1
        
        # Attempt to paste
        if command -v xdotool &> /dev/null; then
            xdotool key ctrl+v 2>/dev/null || ydotool key ctrl+v 2>/dev/null || true
        fi
    fi
}

# Even simpler version using cliphist's built-in wofi integration if available
cliphist_wofi() {
    # Check if cliphist supports wofi directly
    if cliphist --help 2>/dev/null | grep -q "wofi\|fuzzel"; then
        # Modern cliphist with launcher support
        cliphist list | wofi --dmenu --prompt="Clipboard History" | cliphist decode | wl-copy
        
        # Paste the result
        sleep 0.1
        xdotool key ctrl+v 2>/dev/null || ydotool key ctrl+v 2>/dev/null || true
    else
        # Fallback to simple method
        simple_menu
    fi
}

# Run the menu
cliphist_wofi

exit 0

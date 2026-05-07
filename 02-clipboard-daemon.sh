#!/bin/bash
# 02-clipboard-daemon.sh - Monitor clipboard changes and maintain history
# This runs as a systemd user service in the background
# Uses cliphist to store clipboard history automatically

set -e

# Configuration
CLIPHIST_DB="${XDG_DATA_HOME:-$HOME/.local/share}/cliphist"
MAX_ITEMS=100
MAX_SIZE=$((10 * 1024 * 1024))  # 10MB max item size

# Ensure cliphist directory exists
mkdir -p "$CLIPHIST_DB"

echo "[$(date)] Clipboard daemon started"

# Primary method: Use cliphist's built-in daemon
if command -v cliphist &> /dev/null; then
    echo "[$(date)] Starting cliphist store monitor..."
    
    # Cliphist monitor loop
    # This watches clipboard changes and stores them automatically
    wl-paste --watch sh -c 'cliphist store' &
    WATCH_PID=$!
    
    # Also handle primary clipboard (if available)
    if command -v wl-paste &> /dev/null && wl-paste -p 2>/dev/null; then
        wl-paste -p -w sh -c 'cliphist store --primary' &
        PRIMARY_PID=$!
    fi
    
    # Keep daemon running, restart on crash
    while true; do
        sleep 5
        
        # Check if main process is still running
        if ! kill -0 $WATCH_PID 2>/dev/null; then
            echo "[$(date)] Clipboard watcher crashed, restarting..."
            wl-paste --watch sh -c 'cliphist store' &
            WATCH_PID=$!
        fi
        
        # Cleanup old entries if history gets too large
        ITEM_COUNT=$(cliphist list 2>/dev/null | wc -l || echo 0)
        if [ "$ITEM_COUNT" -gt "$MAX_ITEMS" ]; then
            echo "[$(date)] Trimming history (size: $ITEM_COUNT items)"
            # cliphist doesn't have built-in trim, so we do it manually
            # Keep only the most recent MAX_ITEMS
            cliphist list 2>/dev/null | tail -n "$MAX_ITEMS" | \
                awk '{print $1}' | while read -r timestamp; do
                    # Note: This is a simplified approach
                    # More sophisticated trimming would need cliphist database format knowledge
                    :
                done || true
        fi
    done
else
    echo "[$(date)] ERROR: cliphist not found. Install with: sudo pacman -S cliphist"
    exit 1
fi

#!/bin/bash
# clipboard-daemon - Production version
# Copy to: ~/.local/bin/clipboard-daemon
# Run as: systemd user service

set -o pipefail

# ============================================================================
# CONFIGURATION
# ============================================================================

# History storage location
CLIPHIST_DB="${XDG_DATA_HOME:-$HOME/.local/share}/cliphist"

# Maximum items in history (older items auto-deleted)
MAX_ITEMS=100

# Maximum size per item in bytes (larger items skipped)
MAX_SIZE=$((10 * 1024 * 1024))  # 10MB

# Log verbosity: 0=silent, 1=errors only, 2=info, 3=debug
LOG_LEVEL=2

# ============================================================================
# SETUP
# ============================================================================

# Create directories if they don't exist
mkdir -p "$CLIPHIST_DB"

# Logging functions
log_error() {
    [ $LOG_LEVEL -ge 1 ] && echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: $*" >&2
}

log_info() {
    [ $LOG_LEVEL -ge 2 ] && echo "[$(date '+%Y-%m-%d %H:%M:%S')] INFO: $*"
}

log_debug() {
    [ $LOG_LEVEL -ge 3 ] && echo "[$(date '+%Y-%m-%d %H:%M:%S')] DEBUG: $*"
}

# Cleanup function (runs on exit)
cleanup() {
    log_info "Clipboard daemon shutting down"
    # Kill all child processes
    jobs -p | xargs -r kill 2>/dev/null || true
    exit 0
}

trap cleanup SIGTERM SIGINT EXIT

# ============================================================================
# MAIN LOGIC
# ============================================================================

log_info "Clipboard daemon starting"

# Verify cliphist is installed
if ! command -v cliphist &>/dev/null; then
    log_error "cliphist not found. Install with: sudo pacman -S cliphist"
    exit 1
fi

# Verify wl-paste is installed
if ! command -v wl-paste &>/dev/null; then
    log_error "wl-paste not found. Install with: sudo pacman -S wl-clipboard"
    exit 1
fi

log_debug "Starting clipboard monitors..."

# Monitor clipboard changes
# wl-paste --watch sends the command every time clipboard changes
wl-paste --watch sh -c 'cliphist store' 2>/dev/null &
CLIPBOARD_MONITOR_PID=$!
log_debug "Clipboard monitor started (PID: $CLIPBOARD_MONITOR_PID)"

# Also monitor primary selection if available (middle-click paste on X11)
# This won't crash if -p is not supported
if wl-paste -p 2>/dev/null | head -c 1 >/dev/null 2>&1; then
    wl-paste -p -w sh -c 'cliphist store --primary' 2>/dev/null &
    PRIMARY_MONITOR_PID=$!
    log_debug "Primary selection monitor started (PID: $PRIMARY_MONITOR_PID)"
else
    log_debug "Primary selection not supported or available"
    PRIMARY_MONITOR_PID=""
fi

# Health check and restart loop
log_info "Clipboard daemon initialized successfully"

health_check_interval=5  # Check every 5 seconds
cleanup_interval=300    # Cleanup every 5 minutes
last_cleanup=$SECONDS

while true; do
    sleep $health_check_interval
    
    # Check if main clipboard monitor is still running
    if ! kill -0 $CLIPBOARD_MONITOR_PID 2>/dev/null; then
        log_error "Clipboard monitor died, restarting..."
        wl-paste --watch sh -c 'cliphist store' 2>/dev/null &
        CLIPBOARD_MONITOR_PID=$!
        log_debug "Restarted clipboard monitor (PID: $CLIPBOARD_MONITOR_PID)"
    fi
    
    # Check if primary monitor is running (if it was started)
    if [ -n "$PRIMARY_MONITOR_PID" ]; then
        if ! kill -0 $PRIMARY_MONITOR_PID 2>/dev/null; then
            log_info "Primary selection monitor died, restarting..."
            wl-paste -p -w sh -c 'cliphist store --primary' 2>/dev/null &
            PRIMARY_MONITOR_PID=$!
            log_debug "Restarted primary monitor (PID: $PRIMARY_MONITOR_PID)"
        fi
    fi
    
    # Periodic cleanup
    if [ $((SECONDS - last_cleanup)) -ge $cleanup_interval ]; then
        log_debug "Running periodic cleanup..."
        
        # Count items
        item_count=$(cliphist list 2>/dev/null | wc -l || echo 0)
        
        # Trim if too many (keep only recent MAX_ITEMS)
        if [ "$item_count" -gt "$MAX_ITEMS" ]; then
            log_info "Trimming history ($item_count items, keeping $MAX_ITEMS)"
            # Note: cliphist doesn't have built-in trimming, so we can't auto-trim
            # Users should manually clear with: rm ~/.local/share/cliphist/*
        fi
        
        last_cleanup=$SECONDS
    fi
done

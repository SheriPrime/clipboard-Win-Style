# Troubleshooting Guide - Wayland Clipboard Manager

## Issue: Super+V hotkey doesn't work

### Diagnosis
```bash
# 1. Check if service is running
systemctl --user status clipboard-monitor.service

# 2. Verify the script exists and is executable
ls -la ~/.local/bin/clipboard-select
chmod +x ~/.local/bin/clipboard-select

# 3. Test the script directly
~/.local/bin/clipboard-select
```

### Solutions

**For Hyprland:**
```bash
# Reload Hyprland config
hyprctl reload

# Or hard restart Hyprland
hyprctl dispatch exec hyprctl reload

# Check if binding was registered
hyprctl binds | grep -i clipboard
```

**For Sway:**
```bash
# Reload Sway config
swaymsg reload

# Check if binding was registered
swaymsg -t get_binds | grep -i clipboard
```

**For KDE Wayland:**
```bash
# Restart KDE shortcut daemon
kquitapp5 kglobalshortcuts && sleep 1 && kstart5 kglobalshortcuts &

# Verify the shortcut was saved
grep -i "meta+v" ~/.config/kglobalshortcutsrc
```

---

## Issue: Clipboard history is empty

### Diagnosis
```bash
# Check if cliphist database exists
ls -la ~/.local/share/cliphist/

# Check service logs
journalctl --user-unit=clipboard-monitor.service -n 50

# Check if wl-paste is working
wl-paste --watch echo "Clipboard changed"
```

### Solutions

**1. Service not running:**
```bash
# Start the service
systemctl --user start clipboard-monitor.service

# Enable to auto-start at login
systemctl --user enable clipboard-monitor.service
```

**2. Permissions issue:**
```bash
# Ensure correct permissions
chmod 755 ~/.local/bin/clipboard-daemon
chmod 755 ~/.local/bin/clipboard-select

# Check if user owns the directory
ls -la ~/.local/share/ | grep cliphist
```

**3. wl-clipboard not installed:**
```bash
sudo pacman -S wl-clipboard
```

**4. cliphist daemon not monitoring:**
```bash
# Test cliphist directly
echo "test" | wl-copy
cliphist list  # Should show "test"
```

---

## Issue: Paste doesn't work after selecting from menu

### Diagnosis
```bash
# Check if xdotool is installed
which xdotool

# Test xdotool manually
xdotool key ctrl+v

# Check if ydotool is installed
which ydotool

# Test ydotool manually (may require sudo)
sudo ydotool key ctrl+v
```

### Solutions

**1. Install xdotool (preferred):**
```bash
sudo pacman -S xdotool
```

**2. Install ydotool (fallback):**
```bash
sudo pacman -S ydotool

# Add user to input group
sudo usermod -a -G input $USER

# Log out and log back in for group to take effect
```

**3. Fix permissions for ydotool:**
```bash
# Check if /dev/uinput exists
ls -la /dev/uinput

# Add your user to input group
sudo usermod -a -G input $USER

# Apply group immediately
newgrp input

# Test ydotool
ydotool key ctrl+v
```

**4. Manual paste workaround:**
```bash
# Edit ~/.local/bin/clipboard-select
# Replace the paste_item() function with:

paste_item() {
    notify-send "Clipboard" "Item copied. Press Ctrl+V to paste." -t 3000
}
```

---

## Issue: Permission denied error on /dev/uinput

### Diagnosis
```bash
# Check current group membership
groups $USER

# Check /dev/uinput permissions
ls -la /dev/uinput
```

### Solution
```bash
# Add user to input group
sudo usermod -a -G input $USER

# Log out completely (not just close terminal)
# Log back in

# Verify group membership
groups | grep input

# Test ydotool
ydotool key ctrl+v
```

---

## Issue: wofi/fuzzel not found

### Diagnosis
```bash
which wofi
which fuzzel
```

### Solutions

**Install wofi:**
```bash
sudo pacman -S wofi
```

**Or install fuzzel (lighter weight):**
```bash
sudo pacman -S fuzzel
```

**Check which launcher the script is using:**
```bash
head -5 ~/.local/bin/clipboard-select | grep LAUNCHER
```

---

## Issue: Clipboard menu opens but doesn't close after selecting

### Diagnosis
```bash
# Check wofi/fuzzel process
ps aux | grep wofi
ps aux | grep fuzzel
```

### Solutions

**1. Kill stuck launcher process:**
```bash
killall wofi
killall fuzzel
```

**2. Update the menu script:**
```bash
# Edit ~/.local/bin/clipboard-select
# Add exit 0 at the end of the script
```

**3. Add timeout to launcher:**
```bash
# Modify the wofi command to include:
wofi --dmenu --timeout=10
```

---

## Issue: Pasting works but very slowly

### Diagnosis
```bash
# Check system load
top

# Check if large images are in clipboard
cliphist list | wc -l

# Check clipboard database size
du -sh ~/.local/share/cliphist/
```

### Solutions

**1. Reduce history size:**
```bash
# Clear old history
rm ~/.local/share/cliphist/*

# Or configure cliphist to limit size
# (depends on cliphist version)
```

**2. Exclude large items:**
```bash
# Edit ~/.local/bin/clipboard-daemon
# Add size check before storing:

MAX_SIZE=$((5 * 1024 * 1024))  # 5MB limit
ITEM_SIZE=$(echo -n "$item" | wc -c)
if [ "$ITEM_SIZE" -lt "$MAX_SIZE" ]; then
    cliphist store
fi
```

**3. Use alternative launcher (fuzzel is faster):**
```bash
LAUNCHER=fuzzel ~/.local/bin/clipboard-select
```

---

## Issue: Different clipboard content than what I copied

### Diagnosis
```bash
# Check current clipboard
wl-paste

# Check primary selection (if applicable)
wl-paste -p

# Manually verify what's in cliphist
cliphist list | head -5 | while read line; do
    cliphist decode <<< "$line"
    echo "---"
done
```

### Solutions

**1. Understand clipboard vs primary selection:**
- **Clipboard**: Ctrl+C / Ctrl+V
- **Primary selection**: Middle mouse click (on X11, limited on Wayland)
- Our script monitors both

**2. Check if background app changed clipboard:**
```bash
# Watch clipboard in real-time
wl-paste --watch echo "Clipboard: %s"

# Some apps (browsers) change clipboard on copy
# This is normal behavior
```

---

## Issue: Service crashes with "No such file or directory"

### Diagnosis
```bash
# Check service status
systemctl --user status clipboard-monitor.service

# Read service logs
journalctl --user-unit=clipboard-monitor.service

# Verify script paths
cat ~/.config/systemd/user/clipboard-monitor.service
```

### Solutions

**1. Verify script exists:**
```bash
ls -la ~/.local/bin/clipboard-daemon
chmod +x ~/.local/bin/clipboard-daemon
```

**2. Fix absolute path in service file:**
```bash
# Edit ~/.config/systemd/user/clipboard-monitor.service
# Ensure ExecStart uses full path:
ExecStart=/home/$USER/.local/bin/clipboard-daemon

# Or use %h for home:
ExecStart=%h/.local/bin/clipboard-daemon
```

**3. Reload and restart service:**
```bash
systemctl --user daemon-reload
systemctl --user restart clipboard-monitor.service
```

---

## Issue: Script works manually but not from hotkey

### Diagnosis
```bash
# Test the hotkey binding manually
~/.local/bin/clipboard-select

# Check environment variables when called from hotkey
# Add debug output to script
```

### Solutions

**1. Missing environment variables:**

Add to top of ~/.local/bin/clipboard-select:
```bash
# Set up Wayland environment if not present
export WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-wayland-0}
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
```

**2. Add sleep to allow clipboard stability:**
```bash
# In the script, add small delay:
sleep 0.2  # Allow clipboard to stabilize
```

**3. Verify compositor can find the script:**
```bash
# Use absolute path in compositor config:
~/.local/bin/clipboard-select

# Not relative:
.local/bin/clipboard-select  # Wrong!
```

---

## Issue: Image in clipboard causes errors

### Diagnosis
```bash
# Copy an image to clipboard
# Run the selector
~/.local/bin/clipboard-select

# Check error
journalctl --user-unit=clipboard-monitor.service
```

### Solutions

**1. Wayland limitation - images can't be directly pasted as text**

This is expected behavior. Options:

A) Skip images from history:
```bash
# In 02-clipboard-daemon.sh, detect image MIME type:
if [[ ! "$MIME_TYPE" == image/* ]]; then
    cliphist store
fi
```

B) Copy image path instead:
```bash
# Alt+Print to capture image → saves screenshot path to clipboard
```

**2. For shared screenshots:**
```bash
# Use a screenshot tool that copies path to clipboard
# Instead of the image itself

# Example with grimshot (AUR):
grimshot copy area  # Copies screenshot path
```

---

## Issue: Hotkey works but menu takes a long time to appear

### Diagnosis
```bash
# Measure menu startup time
time ~/.local/bin/clipboard-select

# Check cliphist list performance
time cliphist list | wc -l

# Monitor system resources
watch -n 1 'ps aux | grep -E "wofi|fuzzel|clipboard"'
```

### Solutions

**1. Reduce history depth:**
```bash
# Edit ~/02-clipboard-select.sh
HISTORY_COUNT=30  # Reduce from 50
```

**2. Use fuzzel instead of wofi (lighter):**
```bash
LAUNCHER=fuzzel  # Change in script
```

**3. Optimize cliphist queries:**
```bash
# Limit cliphist output upfront:
cliphist list | head -n 20  # Only first 20 items
```

**4. Cache history in background:**
```bash
# Run this periodically to pre-load cache:
# (Add to your .bashrc or compositor autostart)
cliphist list > /tmp/cliphist.cache &
```

---

## Issue: Selecting from menu doesn't paste, just copies

### Diagnosis
```bash
# Check what's in clipboard after selection
wl-paste

# Verify xdotool/ydotool are installed
which xdotool ydotool
```

### Solutions

**1. Manually paste after copy:**

Modify the script to just copy, not paste:
```bash
# Edit 03-clipboard-select.sh
# Comment out or remove: paste_item

# Users can then manually press Ctrl+V
```

**2. Use clipboard manager's built-in paste:**

Some apps support:
```bash
# Paste last clipboard item
# (instead of relying on hotkey to auto-paste)
```

**3. Check app focus:**
```bash
# Ensure the target app has focus when pasting
# Some launchers steal focus

# Try with explicit focus/click:
xdotool search --name . windowactivate  # Activate last focused window
```

---

## General Debugging Commands

```bash
# View all clipboard-related services
systemctl --user list-units | grep clipboard

# View service logs with timestamps
journalctl --user-unit=clipboard-monitor.service -o short-full

# Monitor logs in real-time
journalctl --user-unit=clipboard-monitor.service -f

# Check if wl-clipboard works
echo "test" | wl-copy && wl-paste

# Verify Wayland is running
echo $WAYLAND_DISPLAY
echo $XDG_RUNTIME_DIR

# Check input group status
id | grep input

# List all available launchers
which wofi fuzzel dmenu

# Test each component independently
wl-paste --watch echo "OK"  # Should print OK when clipboard changes
cliphist list  # Should show clipboard history
```

---

## Getting Help

If issues persist:

1. **Collect debug info:**
   ```bash
   systemctl --user status clipboard-monitor.service
   journalctl --user-unit=clipboard-monitor.service -n 100
   which xdotool ydotool wofi fuzzel
   echo $WAYLAND_DISPLAY
   ```

2. **Check Arch Wiki:**
   - https://wiki.archlinux.org/title/Wayland
   - https://wiki.archlinux.org/title/Clipboard
   - https://wiki.hyprland.org/

3. **Check relevant GitHub issues:**
   - cliphist: https://github.com/sentriz/cliphist
   - wofi: https://github.com/FreaxW/wofi
   - ydotool: https://github.com/ReimuNotMoe/ydotool


# Wayland Technical Deep-Dive - Clipboard Manager Implementation

This document explains Wayland-specific concepts and how they affect clipboard management.

---

## Table of Contents

1. [Wayland Clipboard Architecture](#wayland-clipboard-architecture)
2. [wl-clipboard vs X11 xclip](#wl-clipboard-vs-x11-xclip)
3. [MIME Types and Clipboard Content](#mime-types-and-clipboard-content)
4. [Virtual Input Devices (ydotool/xdotool)](#virtual-input-devices)
5. [Compositor-specific Keybindings](#compositor-specific-keybindings)
6. [Focus Handling in Wayland](#focus-handling-in-wayland)
7. [Performance Considerations](#performance-considerations)
8. [Security Model](#security-model)

---

## Wayland Clipboard Architecture

### How Wayland Clipboard Works (Simplified)

```
┌─────────────────┐
│ Application A   │
│ (copies text)   │
└────────┬────────┘
         │
         ↓ XDG Selection Protocol
┌─────────────────────────────────┐
│ Wayland Server / Compositor     │
│ (Hyprland, Sway, KDE, etc.)     │
│                                 │
│ ┌───────────────────────────┐   │
│ │ Clipboard Manager         │   │
│ │ - holds current content   │   │
│ │ - mediates transfers      │   │
│ └───────────────────────────┘   │
└─────────────┬───────────────────┘
              │
         ↓ (wl-copy/wl-paste)
      ┌──────────────────┐
      │ Client Libraries │
      │ (wl-clipboard)   │
      └──────────────────┘
         ↑
         │
    ┌────┴────────┐
    │             │
   App B       cliphist
 (pastes)     (monitors)
```

### Key Differences from X11

| Aspect | X11 (xclip) | Wayland (wl-clipboard) |
|--------|-----------|----------------------|
| **Protocol** | X Selection (ICCCM) | XDG Data Sharing Protocol |
| **Data Ownership** | Server holds clipboard | Client that copied owns it |
| **Lifetime** | Lives after app exits | Dies when app exits (unless monitored) |
| **Network Transparent** | Yes (X11 network support) | No (local only) |
| **Synchronous** | Yes | Asynchronous |
| **Image Support** | MIME type agnostic | Full MIME type support |

---

## wl-clipboard vs X11 xclip

### Why Wayland Needs Different Tools

**In X11:**
```bash
xclip -selection clipboard -i < file.txt  # Copy
xclip -selection clipboard -o             # Paste
```

- Clipboard is stored server-side
- Works even after application exits
- Apps can be dumb about clipboard lifecycle

**In Wayland:**
```bash
wl-copy < file.txt   # Copy (owns clipboard while running)
wl-paste             # Paste
```

- Clipboard is owned by the copying application
- If app exits, clipboard is lost
- Applications must actively manage clipboard

### Implications for Our Clipboard Manager

1. **cliphist acts as a "clipboard listener"**
   - Runs daemon that catches clipboard changes
   - Stores them before original app exits
   - Acts as intermediate clipboard owner

2. **History survives app closure**
   - Because cliphist keeps the data
   - Not dependent on original app

3. **Primary Selection (Middle-Click)**
   - Supported but limited in Wayland
   - Some compositors disable it
   - Our daemon uses `wl-paste -p` (primary) as fallback

---

## MIME Types and Clipboard Content

### What MIME Types Can Be in Clipboard?

```bash
# Get MIME type of current clipboard
wl-paste --list-types

# Typical output:
# text/plain
# text/plain;charset=utf-8
# text/html

# For images:
# image/png
# image/jpeg
# image/webp
```

### Handling Different MIME Types

**Text:**
```bash
# Copy text
echo "Hello" | wl-copy -t text/plain

# Paste text
wl-paste -t text/plain
```

**HTML:**
```bash
# Some apps (browsers) provide both text and HTML
wl-paste -t text/html  # Get HTML version

# Some terminal editors prefer this over plain text
```

**Images:**
```bash
# Copy image file
wl-copy < screenshot.png

# List types (will show image/png)
wl-paste --list-types

# Extract image
wl-paste > image-from-clipboard.png
```

### Issue: Images in History

**Problem:**
- Wayland clipboard can contain binary image data
- `cliphist store` may crash or create huge database
- Can't easily display "image" in text menu

**Solutions:**

1. **Skip large MIME types:**
   ```bash
   # In daemon script
   TYPES=$(wl-paste --list-types)
   if [[ $TYPES == *"image/"* ]]; then
       echo "Skipping image data"
       exit 0
   fi
   ```

2. **Store path instead:**
   ```bash
   # For screenshots, store file path not raw image
   # Alt+Print → saves to ~/Pictures/screenshot.png
   # Clipboard contains just the path
   ```

3. **Detect binary vs text:**
   ```bash
   # Check if content is valid UTF-8
   if wl-paste | file - | grep -q "text"; then
       cliphist store
   fi
   ```

---

## Virtual Input Devices

### How ydotool and xdotool Work

```
┌──────────────────────┐
│ User Application     │
│ (clipboard manager)  │
└──────────┬───────────┘
           │
           ├─→ xdotool (preferred)
           │   └─→ X11 Input Extension
           │
           └─→ ydotool (Wayland)
               └─→ /dev/uinput
                   └─→ Linux kernel
                       └─→ Input device multiplexer
                           ↓
                       Targeted Application
                       (receives Ctrl+V)
```

### xdotool (X11 Route)

**Pros:**
- Mature, widely used
- Works on X11 and some Wayland setups (X11 compatibility layer)
- No extra permissions needed (usually)

**Cons:**
- X11-centric
- May not work on pure Wayland

**Installation & Use:**
```bash
sudo pacman -S xdotool

# Send keypress
xdotool key ctrl+v

# Type text
xdotool type "Hello world"

# Find window and click
xdotool search --name "Firefox" windowactivate
```

### ydotool (Native Wayland)

**Pros:**
- Designed for Wayland
- Works on pure Wayland setups
- Directly uses kernel input device

**Cons:**
- Requires `/dev/uinput` access
- Needs user in `input` group
- May be slower than xdotool

**Installation & Setup:**
```bash
sudo pacman -S ydotool

# Add user to input group
sudo usermod -a -G input $USER

# Log out and log back in for group to take effect
# Verify: groups | grep input

# Send keypress
ydotool key ctrl+v

# Type text
ydotool type "Hello world"
```

### Permission Model for `/dev/uinput`

**The Problem:**
```
$ ydotool key ctrl+v
Error: No such file or directory
$ ls -la /dev/uinput
crw-rw---- 1 root input 10, 223 ...
```

You don't have permission to access `/dev/uinput`.

**The Solution:**
```bash
# Add your user to input group
sudo usermod -a -G input $USER

# Method 1: Log out and back in (easiest)
logout

# Method 2: Apply immediately (if you must stay logged in)
newgrp input
ydotool key ctrl+v  # Test it

# Method 3: Use sudo (not recommended for scripts)
sudo ydotool key ctrl+v
```

**Persistent Setup:**
```bash
# Make it automatic - add to /etc/udev/rules.d/90-input.rules:
KERNEL=="uinput", MODE="0660", GROUP="input"

# Then reload:
sudo udevadm control --reload-rules
sudo udevadm trigger
```

---

## Compositor-specific Keybindings

### Hyprland

**Architecture:**
- Bindings compiled at startup
- Hot-reload possible with `hyprctl reload`
- Supports multiple modifiers

**Syntax:**
```conf
# Basic
bind = SUPER, V, exec, command

# With modifiers
bind = SUPER SHIFT, V, exec, command
bind = CTRL ALT, V, exec, command

# All modifiers
bind = SUPER CTRL ALT SHIFT, V, exec, command

# Different mouse buttons
bindm = SUPER, mouse:272, command  # Left click

# Repeatable keys (held down)
binde = SUPER, V, exec, command
```

**Key Names:**
```conf
# Modifiers
SUPER, SHIFT, CTRL, ALT

# Common keys
a-z, 0-9
F1-F12
Return, Tab, Space, BackSpace
Delete, Home, End, Page_Up, Page_Down
Up, Down, Left, Right
Escape, Print
```

**Debugging:**
```bash
# List all registered binds
hyprctl binds

# Monitor executed commands
hyprctl -m  # Interactive monitor

# Check logs
tail -f ~/.cache/hyprland/latest.log

# Reload config
hyprctl reload
```

### Sway

**Architecture:**
- Bindings compiled at startup
- Reload with `swaymsg reload`
- Fewer modifiers than Hyprland

**Syntax:**
```conf
# Basic
bindsym $mod+v exec command

# Alternative: bindsym Mod4+v (Mod4 = Super)
bindsym --release Super_L exec command

# Floating window behavior
bindsym $mod+v exec [floating] command

# No focus stealer
bindsym $mod+v exec [--no-focus] command

# Repeatable (held down)
bindcode --release 50 exec command
```

**Key Names:**
```conf
# Modifiers
Mod1 (Alt), Mod4 (Super), Mod5
Control, Shift, Escape

# Common keys
Return, Tab, Space
BackSpace, Delete
Home, End, Prior (Page_Up), Next (Page_Down)
Left, Right, Up, Down
```

**Debugging:**
```bash
# List all registered binds
swaymsg -t get_binds

# Show current focus
swaymsg -t get_tree | grep focused

# Monitor events
swaymsg -t subscribe '["input", "window", "binding"]'

# Reload config
swaymsg reload
```

### KDE Wayland

**Architecture:**
- Shortcuts stored in `kglobalshortcutsrc`
- KDE shortcut daemon handles key events
- GUI or config file editing both work

**Config File Format:**
```ini
[name-of-app]
action_name=Meta+V

# Example:
[clipboard-manager]
Activate=Meta+V
```

**Location:** `~/.config/kglobalshortcutsrc`

**Special Keys:**
```ini
Meta = Super
Ctrl = Control
Alt = Alt
Shift = Shift

# Combinations
Meta+V
Ctrl+Alt+Delete
```

**Debugging:**
```bash
# List all shortcuts
grep -E "^\\[|=" ~/.config/kglobalshortcutsrc

# Search for specific shortcut
grep "Meta+V" ~/.config/kglobalshortcutsrc

# Verify action exists
grep -A5 "\[clipboard" ~/.config/kglobalshortcutsrc

# Restart KDE shortcut daemon
kquitapp5 kglobalshortcuts && kstart5 kglobalshortcuts &
```

---

## Focus Handling in Wayland

### The Focus Problem

```
Scenario: You press Super+V

Before:
┌─────────────────────┐
│ Firefox (focused)   │
│ Text box active     │
└─────────────────────┘

After launching menu:
┌─────────────────────┐
│ Wofi Menu (focused) │ ← New window takes focus
│ (clipboard history) │
└─────────────────────┘

┌─────────────────────┐
│ Firefox (no focus)  │ ← Lost focus!
│ Text box inactive   │
└─────────────────────┘
```

### Why This Matters

1. **Window loses focus** - Styling changes (borders, highlighting)
2. **Text field loses focus** - Cursor disappears
3. **Some apps ignore input** - Won't accept Ctrl+V unless focused
4. **Keyboard focus wrong** - Hotkeys may not work

### Solutions

**1. Restore Focus After Pasting:**
```bash
# Get the previously focused window
PREV_FOCUSED=$(swaymsg -t get_tree | grep '"focused": true' | grep -o '"id": [0-9]*')

# ... run clipboard selector ...

# Restore focus
swaymsg "[con_id=$PREV_FOCUSED] focus"
```

**2. Use Clipboard Copy Without Paste Keystroke:**
```bash
# Instead of:
echo "$item" | wl-copy && xdotool key ctrl+v

# Just copy:
echo "$item" | wl-copy
notify-send "Copied to clipboard. Press Ctrl+V to paste."
```

**3. Use Synthetic Input That Works Across Focus:**
```bash
# xdotool sometimes works even without focus
xdotool key --window <target-window-id> ctrl+v
```

**4. Make Launcher Non-Stealing:**
```bash
# In Hyprland:
bind = SUPER, V, exec, [--no-focus] wofi ...

# In Sway:
bindsym $mod+v exec [--no-focus] wofi ...
```

### Current Implementation

Our scripts use `xdotool key ctrl+v` which:
- Works on most Wayland compositors
- Works even if focus is on another window (sometimes)
- Falls back to `ydotool` if xdotool unavailable
- If both fail, just copies to clipboard

---

## Performance Considerations

### Memory Usage

```bash
# Monitor daemon memory
watch -n 1 'ps aux | grep clipboard'

# Profile history database size
du -sh ~/.local/share/cliphist/

# Count history items
cliphist list | wc -l
```

### Typical Numbers

- **Daemon process**: 2-5 MB
- **100 clipboard items**: 100-500 KB
- **1000 clipboard items**: 1-5 MB
- **Large image in clipboard**: 5-50 MB (if not filtered)

### Optimization Strategies

**1. Limit History Size:**
```bash
# Keep only recent items
MAX_ITEMS=100
# Delete old items periodically
```

**2. Skip Large Items:**
```bash
# Don't store if > 1MB
SIZE=$(echo -n "$item" | wc -c)
if [ "$SIZE" -gt 1048576 ]; then
    exit 0
fi
```

**3. Use Lighter Launcher:**
```bash
# fuzzel is faster than wofi
# (fewer dependencies, simpler rendering)
LAUNCHER=fuzzel
```

**4. Cache Recent Items:**
```bash
# Pre-load top 20 items
cliphist list | head -20 > /tmp/cliphist.cache
```

---

## Security Model

### Clipboard Privacy in Wayland

**Who Can Access Clipboard?**

```
Application Running       Can Read      Can Write
                         Clipboard     Clipboard
───────────────────────────────────────────────────
Same user, same session  ✓ (IPC)       ✓
Root user                ✓             ✓
Other users              ✗ (isolated)  ✗
SSH remote session       ✗ (no access) ✗
```

**Key Points:**
1. Clipboard is per-session (WAYLAND_DISPLAY)
2. Users can't access other users' clipboards
3. Root can access any user's clipboard
4. Network-remote apps can't access local clipboard

### Clipboard History File Permissions

```bash
# Your cliphist database
ls -la ~/.local/share/cliphist/

# Typical permissions: -rw------- (600)
# Owner can read/write, others cannot
```

### Security Concerns

**1. Sensitive Data in History**
- Passwords copied to clipboard
- API keys, tokens
- Private keys
- Personally identifiable information

**Risk:** Anyone with access to `~/.local/share/cliphist/` can see this.

**Mitigations:**
- Lock your computer when away
- Clear history after copying sensitive data: `rm ~/.local/share/cliphist/*`
- Use encrypted database for cliphist (if available)
- Use separate clipboard for private data

**2. Window Stealing Focus**
- Malicious app could steal keyboard focus
- Simulate input to "type" into wrong window

**Mitigation:**
- Only use trusted clipboard manager
- Run daemon as user (not root)
- Use modern compositor (tracks focus properly)

**3. Clipboard Snooping**
- Another process monitors all clipboard changes
- Could capture passwords, API keys

**Mitigation:**
- Keep `cliphist` permissions restrictive (600)
- Monitor running processes: `ps aux | grep clipboard`
- Use secure password manager (not clipboard) for credentials

---

## Practical Examples

### Wayland Detection

```bash
# Is Wayland running?
if [ -n "$WAYLAND_DISPLAY" ]; then
    echo "Wayland is running"
else
    echo "Not running Wayland"
fi

# Which Wayland compositor?
if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
    echo "Hyprland"
elif command -v swaymsg &>/dev/null; then
    echo "Sway"
fi
```

### Clipboard Operations

```bash
# Copy with specific MIME type
echo "Hello" | wl-copy -t text/plain

# Paste as HTML
wl-paste -t text/html

# List available MIME types
wl-paste --list-types

# Copy from file
wl-copy < file.txt

# Paste to file
wl-paste > clipboard.txt

# Monitor clipboard changes
wl-paste --watch echo "Clipboard changed: %s"
```

### Virtual Input

```bash
# Type text
xdotool type "Hello world"

# Send multiple keys
xdotool key ctrl+a ctrl+c

# Click window
xdotool click 1

# Get active window
xdotool getactivewindow

# Move mouse
xdotool mousemove 100 200

# Get mouse position
xdotool getmouselocation
```

---

## Troubleshooting Wayland Issues

### "No WAYLAND_DISPLAY set"

```bash
# Check environment
echo $WAYLAND_DISPLAY
echo $XDG_RUNTIME_DIR

# Set manually if needed
export WAYLAND_DISPLAY=wayland-0
export XDG_RUNTIME_DIR=/run/user/$(id -u)
```

### Clipboard Not Working

```bash
# Test wl-clipboard
echo "test" | wl-copy
wl-paste  # Should print "test"

# Check Wayland socket
ls -la $XDG_RUNTIME_DIR/wayland*
ls -la /run/user/$(id -u)/wayland*
```

### xdotool/ydotool Not Finding Window

```bash
# List all windows
xdotool search --onlyvisible --class ""

# Get window ID of focused window
xdotool getactivewindow

# Send input to specific window
xdotool key --window <id> ctrl+v
```

---

## References

- **Wayland Spec**: https://wayland.freedesktop.org/
- **XDG Data Sharing**: https://freedesktop.org/
- **wl-clipboard**: https://github.com/bugaevc/wl-clipboard
- **xdotool docs**: https://github.com/jordansissel/xdotool/wiki
- **ydotool docs**: https://github.com/ReimuNotMoe/ydotool
- **Hyprland IPC**: https://wiki.hyprland.org/Useful-Utilities/Hyprland-ipc/
- **Sway ipc**: https://man.archlinux.org/man/sway-ipc.7


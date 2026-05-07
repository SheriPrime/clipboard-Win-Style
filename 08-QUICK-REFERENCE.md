# Quick Reference Card - Wayland Clipboard Manager

Print this or keep it open while setting up.

## Installation Quick Start

```bash
# 1. Install packages
sudo pacman -S wl-clipboard cliphist wofi ydotool xclip

# 2. Create directories
mkdir -p ~/.local/bin ~/.config/systemd/user ~/.local/share/cliphist

# 3. Copy scripts (from ~/Documents/clipboard/)
cp 02-clipboard-daemon.sh ~/.local/bin/clipboard-daemon
cp 03-clipboard-select.sh ~/.local/bin/clipboard-select
chmod +x ~/.local/bin/clipboard-{daemon,select}

# 4. Copy service
cp 04-clipboard-monitor.service ~/.config/systemd/user/
systemctl --user daemon-reload

# 5. Add permissions (one-time)
sudo usermod -a -G input $USER
# Then log out and log back in

# 6. Add hotkey to your compositor config (see below)

# 7. Enable service
systemctl --user enable --now clipboard-monitor.service

# 8. Test
echo "test" | wl-copy
# Press Super+V
```

---

## Hotkey Setup by Compositor

### Hyprland

File: `~/.config/hypr/hyprland.conf`

```conf
bind = SUPER, V, exec, ~/.local/bin/clipboard-select
```

Test: `hyprctl reload`

### Sway

File: `~/.config/sway/config`

```conf
bindsym $mod+v exec ~/.local/bin/clipboard-select
```

Test: `swaymsg reload`

### KDE Wayland

File: System Settings → Shortcuts & Gestures → Custom Shortcuts
- Trigger: `Meta+V`
- Action: `/home/$USER/.local/bin/clipboard-select`

Test: Log out and back in

### GNOME Wayland

File: Settings → Keyboard → Custom Shortcuts (GUI)
- Name: "Clipboard Manager"
- Command: `/home/$USER/.local/bin/clipboard-select`
- Shortcut: `Super+V`

Or CLI:
```bash
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/']"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ name "Clipboard Manager"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ command "/home/$USER/.local/bin/clipboard-select"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ binding "Super_L+v"
```

Test: Press `Super+V`

---

## Common Commands

```bash
# Check if running
systemctl --user status clipboard-monitor.service

# View clipboard history
cliphist list | head -20

# Clear history
rm ~/.local/share/cliphist/*

# View daemon logs
journalctl --user-unit=clipboard-monitor.service -f

# Test scripts manually
~/.local/bin/clipboard-select

# Copy something to clipboard
echo "Hello" | wl-copy

# Paste
wl-paste

# List MIME types in clipboard
wl-paste --list-types

# Add permissions for ydotool
sudo usermod -a -G input $USER
# Log out and back in
```

---

## Troubleshooting

| Issue | Command | Solution |
|-------|---------|----------|
| Service not running | `systemctl --user status clipboard-monitor` | `systemctl --user start clipboard-monitor.service` |
| Hotkey doesn't work | `hyprctl reload` (Hyprland) or `swaymsg reload` (Sway) | Reload compositor config |
| Empty history | `cliphist list` | Service may not be running |
| Permission denied | `ls -la /dev/uinput` | `sudo usermod -a -G input $USER` (log out/in) |
| Scripts not found | `ls -la ~/.local/bin/clipboard-*` | Copy scripts and `chmod +x` |
| Paste doesn't work | `which xdotool` | Install: `sudo pacman -S xdotool` |

---

## File Locations

```
~/.local/bin/
  ├── clipboard-daemon          (background monitor)
  └── clipboard-select          (menu/selector)

~/.config/systemd/user/
  └── clipboard-monitor.service (systemd service)

~/.local/share/cliphist/
  └── (clipboard history database)
```

---

## Key Files to Edit

1. **Hotkey Binding:**
   - Hyprland: `~/.config/hypr/hyprland.conf` (add `bind = SUPER, V, exec, ...`)
   - Sway: `~/.config/sway/config` (add `bindsym $mod+v exec ...`)
   - KDE: System Settings → Shortcuts & Gestures

2. **Daemon Script:**
   - `~/.local/bin/clipboard-daemon` (if custom modifications needed)

3. **Menu Script:**
   - `~/.local/bin/clipboard-select` (if custom modifications needed)

---

## Advanced Config

### Reduce History Size
Edit `~/.local/bin/clipboard-daemon`:
```bash
MAX_ITEMS=50  # Instead of 100
```

### Use Fuzzel (Faster)
Edit `~/.local/bin/clipboard-select`:
```bash
LAUNCHER="fuzzel"  # Instead of "wofi"
```

### Skip Large Items
Edit `~/.local/bin/clipboard-daemon`:
```bash
MAX_SIZE=$((5*1024*1024))  # 5MB instead of 10MB
```

### Clear History on Boot
Add to `~/.bashrc`:
```bash
# Clear old clipboard history on login
rm -f ~/.local/share/cliphist/* 2>/dev/null || true
```

---

## One-Liner Tests

```bash
# Is Wayland running?
[ -n "$WAYLAND_DISPLAY" ] && echo "Yes" || echo "No"

# Can we copy/paste?
echo "test" | wl-copy && wl-paste

# Does cliphist work?
echo "test" | wl-copy && cliphist list

# Can xdotool send keys?
xdotool key ctrl+c

# Can ydotool send keys?
ydotool key ctrl+c

# How many items in history?
cliphist list | wc -l

# What's in current clipboard?
wl-paste

# What MIME types available?
wl-paste --list-types
```

---

## Quick Fixes

### Service keeps crashing
```bash
# Check logs
journalctl --user-unit=clipboard-monitor.service -n 20

# Restart
systemctl --user restart clipboard-monitor.service
```

### Hotkey not responding
```bash
# Hyprland
hyprctl reload

# Sway
swaymsg reload

# KDE
kquitapp5 plasmashell && kstart5 plasmashell &
```

### Paste not working
```bash
# Try xdotool
xdotool key ctrl+v

# Or try ydotool
ydotool key ctrl+v

# Or just copy (manual paste)
# (Edit script to skip automatic paste)
```

---

## Performance Tips

- Use `fuzzel` instead of `wofi` for faster menu
- Limit history items to 50 instead of 100
- Skip large items (images > 5MB)
- Clear history periodically

---

## Security Notes

- History stored in `~/.local/share/cliphist/` (user-readable)
- Sensitive data (passwords, API keys) will be in history
- Clear history after copying sensitive data: `rm ~/.local/share/cliphist/*`
- Lock your computer when away

---

## Still Have Issues?

1. Check [06-TROUBLESHOOTING.md](06-TROUBLESHOOTING.md) for detailed help
2. View [07-WAYLAND-TECHNICAL-NOTES.md](07-WAYLAND-TECHNICAL-NOTES.md) for technical deep-dive
3. Check system logs: `journalctl --user -xe | tail -50`
4. Verify each component works: Test `wl-copy`, `cliphist`, `wofi`, `xdotool` individually


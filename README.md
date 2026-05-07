# Wayland Clipboard Manager for Arch Linux - Complete Guide

**A Windows-style clipboard manager that runs on Wayland (Arch Linux, Hyprland, Sway, KDE)**

## What You Get

✅ Global Super+V hotkey to open clipboard history  
✅ Search and navigate with arrow keys  
✅ One-click paste to any application  
✅ Persistent history across reboots  
✅ No X11 dependencies - pure Wayland  
✅ Lightweight (~10MB total)  
✅ Works with Hyprland, Sway, KDE Wayland, and any Wayland compositor  

## Files in This Directory

```
├── 00-IMPLEMENTATION-PLAN.md          ← Architecture & tool explanation
├── 01-INSTALL.sh                       ← Automated installer
├── 02-clipboard-daemon.sh              ← Background history monitor
├── 03-clipboard-select.sh              ← Main menu/selector script
├── 04-clipboard-monitor.service        ← Systemd user service
├── 05-HYPRLAND-CONFIG.md               ← Hyprland setup
├── 05-SWAY-CONFIG.md                   ← Sway setup
├── 05-KDE-WAYLAND-CONFIG.md            ← KDE Wayland setup
├── 06-TROUBLESHOOTING.md               ← Debugging guide
└── README.md                           ← This file
```

## Quick Start (5 minutes)

### Fastest: Auto-Detect Everything

```bash
cd ~/Documents/clipboard/
chmod +x SMART-INSTALL.sh
./SMART-INSTALL.sh
```

The smart installer automatically detects your desktop environment (Hyprland, Sway, KDE, GNOME, etc.) and configures everything for you - including the hotkey binding, permissions, and systemd service.

📖 See [SMART-INSTALL-GUIDE.md](SMART-INSTALL-GUIDE.md) for details

### Alternative: Manual Setup

For step-by-step control, follow [09-COMPLETE-SETUP-GUIDE.md](09-COMPLETE-SETUP-GUIDE.md)

---

## How It Works

### Data Flow

1. **Monitor Phase** (`clipboard-daemon.sh`)
   - Runs continuously in background (systemd user service)
   - Watches for clipboard changes via `wl-paste --watch`
   - Automatically stores each new item in `~/.local/share/cliphist/` using `cliphist`
   - Handles both regular and primary clipboard

2. **Selection Phase** (when you press `Super+V`)
   - `clipboard-select.sh` launches
   - Retrieves history from `cliphist`
   - Shows menu in `wofi` or `fuzzel`
   - You select an item with arrow keys + Enter

3. **Paste Phase**
   - Selected item copied back to clipboard via `wl-copy`
   - Automatic keystroke simulation: `xdotool key ctrl+v`
   - If no xdotool: falls back to `ydotool`
   - If neither available: just copies to clipboard (you manually paste with Ctrl+V)

---

## Detailed Setup by Compositor

### Hyprland Setup

1. **Add to `~/.config/hypr/hyprland.conf`:**
   ```conf
   # Clipboard manager
   bind = SUPER, V, exec, ~/.local/bin/clipboard-select
   ```

2. **Reload Hyprland:**
   ```bash
   hyprctl reload
   ```

3. **Verify it's registered:**
   ```bash
   hyprctl binds | grep -i clipboard
   ```

📖 See [05-HYPRLAND-CONFIG.md](05-HYPRLAND-CONFIG.md) for advanced options.

---

### GNOME Wayland Setup

1. **Via GUI (easiest):**
   - System Settings → Keyboard → Custom Shortcuts
   - Click "+" to add new
   - Name: "Clipboard Manager"
   - Command: `/home/$USER/.local/bin/clipboard-select`
   - Shortcut: Press `Super+V`
   - Save

2. **Or via command line:**
   ```bash
   gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings \
     "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/']"
   gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
     name "Clipboard Manager"
   gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
     command "/home/$USER/.local/bin/clipboard-select"
   gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
     binding "Super_L+v"
   ```

3. **Verify it works:**
   - Press `Super+V`
   - Clipboard menu should appear

📖 See [05-GNOME-WAYLAND-CONFIG.md](05-GNOME-WAYLAND-CONFIG.md) for troubleshooting.

---

### Sway Setup

1. **Add to `~/.config/sway/config`:**
   ```conf
   # Clipboard manager
   bindsym $mod+v exec ~/.local/bin/clipboard-select
   ```

2. **Reload Sway:**
   ```bash
   swaymsg reload
   # Or press: Mod+Shift+C (if configured as default)
   ```

3. **Verify it's registered:**
   ```bash
   swaymsg -t get_binds | grep -i clipboard
   ```

📖 See [05-SWAY-CONFIG.md](05-SWAY-CONFIG.md) for advanced options.

---

### KDE Wayland Setup

1. **Via GUI (easiest):**
   - Open System Settings
   - Go to: Shortcuts & Gestures → Custom Shortcuts
   - Click: Create New
   - Set:
     - Description: "Clipboard Manager"
     - Trigger: `Meta+V` (or your preferred key)
     - Action: `/home/$USER/.local/bin/clipboard-select`
   - Save

2. **Or manually edit `~/.config/kglobalshortcutsrc`:**
   ```ini
   [clipboard-manager]
   Activate=Meta+V
   ```

3. **Restart KDE for changes to take effect:**
   ```bash
   kquitapp5 plasmashell && kstart5 plasmashell &
   ```

📖 See [05-KDE-WAYLAND-CONFIG.md](05-KDE-WAYLAND-CONFIG.md) for troubleshooting.

---

## Common Workflows

### Copy from a file to clipboard

```bash
# Copy file contents to clipboard
cat file.txt | wl-copy

# Press Super+V, select the line you want
# It pastes automatically
```

### Search clipboard history

```bash
# Open menu with Super+V
# Type to fuzzy search
# Arrow keys to navigate
# Enter to paste
```

### View history from terminal

```bash
# List all clipboard items
cliphist list | wl-paste

# Decode last item
cliphist list | tail -1 | cliphist decode

# Count items in history
cliphist list | wc -l
```

### Clear clipboard history

```bash
# Delete all history
rm ~/.local/share/cliphist/*

# Restart daemon
systemctl --user restart clipboard-monitor.service
```

---

## Dependencies Explained

| Tool | Purpose | Why Needed |
|------|---------|-----------|
| `wl-clipboard` | Access Wayland clipboard | Core functionality |
| `cliphist` | Store/retrieve clipboard history | Persistent history database |
| `wofi` or `fuzzel` | Menu launcher | User interface for selection |
| `xdotool` | Simulate keyboard input | Auto-paste (Ctrl+V) |
| `ydotool` | Virtual input device | Fallback for xdotool |
| `systemd` | Background service | Keep daemon running |

**Minimal installation:**
```bash
sudo pacman -S wl-clipboard cliphist wofi xdotool
```

---

## Wayland-Specific Gotchas

### 1. **Focus When Launcher Opens**
- Wayland doesn't always preserve app focus when showing a menu
- **Solution**: Use `xdotool key ctrl+v` to paste (this works regardless of focus)

### 2. **Virtual Keyboard Limitations**
- Some apps don't accept virtual keyboard input (Ctrl+V)
- **Workaround**: Configure the script to just copy to clipboard, users manually paste

### 3. **Image Clipboard Items**
- Wayland doesn't support copying images as text (unlike X11 `xclip`)
- **Solution**: Detect MIME type, skip images or store path instead

### 4. **Primary Selection (Middle-Click Paste)**
- Wayland has limited support for primary selection
- **Current approach**: Monitor both with `wl-paste` and `wl-paste -p`

### 5. **Permissions for `/dev/uinput` (ydotool)**
- `ydotool` needs direct access to virtual input device
- **Solution**: Add user to `input` group: `sudo usermod -a -G input $USER`

---

## Troubleshooting Quick Reference

| Problem | Quick Fix |
|---------|-----------|
| Hotkey doesn't work | `hyprctl reload` (Hyprland) or `swaymsg reload` (Sway) |
| History empty | `systemctl --user status clipboard-monitor.service` |
| Paste doesn't work | Install `xdotool`: `sudo pacman -S xdotool` |
| Permission denied | `sudo usermod -a -G input $USER` then log out/in |
| Menu slow | Reduce history size or use `fuzzel` instead of `wofi` |
| Script not found | `ls -la ~/.local/bin/clipboard-select` and chmod +x |

📖 See [06-TROUBLESHOOTING.md](06-TROUBLESHOOTING.md) for detailed diagnostics.

---

## Uninstall

To completely remove:

```bash
# Stop and disable service
systemctl --user stop clipboard-monitor.service
systemctl --user disable clipboard-monitor.service

# Remove scripts
rm ~/.local/bin/clipboard-daemon
rm ~/.local/bin/clipboard-select

# Remove service file
rm ~/.config/systemd/user/clipboard-monitor.service

# Remove systemd cache
systemctl --user daemon-reload

# Remove clipboard history
rm -rf ~/.local/share/cliphist/

# Remove hotkey binding from your compositor config
# (Edit ~/.config/hypr/hyprland.conf or ~/.config/sway/config)

# Optional: Uninstall packages (if not used elsewhere)
sudo pacman -R wl-clipboard cliphist wofi xdotool
```

---

## Advanced Configuration

### Custom History Limit

Edit `02-clipboard-daemon.sh`:
```bash
MAX_ITEMS=100        # Number of items to keep (default)
MAX_SIZE=$((10*1024*1024))  # Max 10MB per item
```

### Custom Launcher (fuzzel instead of wofi)

Edit `03-clipboard-select.sh`:
```bash
LAUNCHER="fuzzel"  # Change from "wofi"
```

### Skip Large Items

Add to `02-clipboard-daemon.sh`:
```bash
SIZE=$(echo -n "$item" | wc -c)
if [ "$SIZE" -gt 1000000 ]; then
    echo "Skipping large item ($SIZE bytes)"
    exit 0
fi
cliphist store
```

### Enable Primary Selection Monitoring

Already enabled by default, but verify in daemon:
```bash
wl-paste -p -w sh -c 'cliphist store --primary'
```

---

## Performance Tips

1. **Use `fuzzel` for faster menu**
   - Lighter than wofi, lower latency
   - Edit LAUNCHER variable in scripts

2. **Limit history to recent items**
   - Edit HISTORY_COUNT in `03-clipboard-select.sh`
   - Default: 50 items

3. **Clear old history regularly**
   - Set up cron job: `0 0 * * 0 rm ~/.local/share/cliphist/*`

4. **Use SSD for clipboard data**
   - By default stored in `~/.local/share/cliphist/`
   - Very fast, minimal I/O

---

## Integration Examples

### With Screenshot Tools

```bash
# Add to clipboard after screenshot
grimshot copy area
~/.local/bin/clipboard-select  # Now you can paste the path
```

### With Text Editors

```bash
# In vim: Insert from clipboard history
:read !cliphist list | wofi --dmenu | cliphist decode

# Or use custom keybinding
nnoremap <leader>p :!~/.local/bin/clipboard-select<CR>
```

### With Shell History

```bash
# Search clipboard + shell history
(history | awk '{print $2-}'; cliphist list) | wofi --dmenu
```

---

## Contributing / Custom Modifications

The scripts are simple bash files - feel free to modify:

- **Add image support**: Detect MIME type and handle differently
- **Add encryption**: Store clipboard in encrypted database
- **Add tagging**: Mark important clipboard items
- **Add sync**: Send clipboard history to another device

See individual files for comments explaining each section.

---

## Related Tools

- **cliphist**: https://github.com/sentriz/cliphist
- **wofi**: https://github.com/FreaxW/wofi
- **fuzzel**: https://codeberg.org/dnkl/fuzzel
- **ydotool**: https://github.com/ReimuNotMoe/ydotool
- **xdotool**: https://github.com/jordansissel/xdotool

---

## License

These scripts are provided as-is for personal use. Modify and redistribute freely.

---

## Questions?

See [06-TROUBLESHOOTING.md](06-TROUBLESHOOTING.md) for detailed Q&A.

For issues with specific tools, check their upstream repositories:
- Arch Linux wiki: https://wiki.archlinux.org/
- Wayland documentation: https://wayland.freedesktop.org/


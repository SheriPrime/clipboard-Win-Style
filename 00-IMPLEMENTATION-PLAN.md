# Wayland Clipboard Manager for Arch Linux - Implementation Plan

## Overview
A Windows-style clipboard manager with Super+V hotkey that maintains a searchable history of clipboard items and allows instant pasting.

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│ Clipboard Change Monitor (cliphist daemon)                  │
│ Monitors wl-clipboard, stores history in ~/.local/share/... │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ↓
         ┌───────────────────────────────┐
         │ Hotkey Daemon                 │
         │ Listens for Super+V           │
         │ (Compositor-native or ydotool)│
         └───────────────┬───────────────┘
                         │
                         ↓
         ┌───────────────────────────────────────────┐
         │ Launcher (wofi or fuzzel)                 │
         │ Displays clipboard history menu           │
         │ Allows arrow-key navigation + Enter       │
         └────────────┬──────────────────────────────┘
                      │
                      ↓
       ┌──────────────────────────────────┐
       │ Paste Handler                    │
       │ Copies selected item to          │
       │ clipboard, simulates Ctrl+V      │
       └──────────────────────────────────┘
```

## Tool Recommendations

### 1. **Clipboard Backend: wl-clipboard**
- Official Wayland clipboard utility
- Provides `wl-copy` and `wl-paste` commands
- Handles both text and images
- No X11 dependency
- **Reason**: Standard for Wayland, works across all compositors

### 2. **History Manager: cliphist**
- Purpose-built clipboard history for Wayland
- Stores history in `~/.local/share/cliphist/` (SQLite or plaintext)
- Integrates with wl-clipboard
- Alternative: `clipman` (more minimal)
- **Reason**: Lightweight, actively maintained, designed for Wayland

### 3. **Menu/Launcher: wofi**
- Lightweight Wayland launcher
- Supports dmenu-like pipes (stdin)
- Fast fuzzy filtering
- Runs on any Wayland compositor
- Alternative: `fuzzel` (even lighter, fewer deps)
- **Reason**: Stable, widely available in Arch repos

### 4. **Hotkey Daemon Options**

#### Option A: **Compositor-native (RECOMMENDED)**
- **Hyprland**: Native `bind` in `hyprland.conf`
- **Sway**: Native `bindsym` in `sway/config`
- **KDE Wayland**: System Settings → Shortcuts & Gestures
- **Reason**: No extra daemon needed, most responsive

#### Option B: **ydotool** (Fallback)
- Global key listener via `/dev/input` (requires permissions)
- Simulates keystrokes via virtual input device
- Works on any Wayland compositor
- **Reason**: Cross-compositor solution, handles permissions via `udev` rules

#### Option C: **evremap** (Advanced)
- Direct input remapping
- More responsive than ydotool
- Complex setup

#### Option D: **GNOME Settings** (GNOME Wayland)
- GNOME has built-in custom shortcuts
- Use GUI: Settings → Keyboard → Custom Shortcuts
- Or CLI: `gsettings` commands
- **Reason**: Native integration, no daemon needed

**We'll support all options with fallback chain**.

### 5. **Paste Simulation**

| Method | Pros | Cons |
|--------|------|------|
| `wl-paste \| target` | Direct, no X11 | App must support stdin |
| `ydotool type` | Works in text fields | Slower, input lag |
| `wl-copy` + Ctrl+V | Fast paste | Requires app focus control |
| `cliphist decode \| xsel` | Handles images | Still X11-dependent |

**Strategy**: 
1. First attempt: `wl-copy` (copy to clipboard, let app paste with Ctrl+V)
2. If app unresponsive: `ydotool type` (slower but works anywhere)
3. For images: notify user to paste manually (Wayland limitation)

---

## Step-by-Step Installation

### 1. Install Dependencies (Arch Linux)

```bash
sudo pacman -S wl-clipboard cliphist wofi ydotool xclip
```

**Packages breakdown**:
- `wl-clipboard`: Wayland clipboard CLI
- `cliphist`: Clipboard history manager
- `wofi`: Launcher UI
- `ydotool`: Virtual input device controller
- `xclip`: Fallback for image handling

### 2. Create Systemd Service Files

```bash
mkdir -p ~/.config/systemd/user/
```

Create service files (provided below).

### 3. Enable Services

```bash
systemctl --user daemon-reload
systemctl --user enable --now cliphist.service
```

### 4. Configure Compositor

Add Super+V binding to your compositor config (Hyprland/Sway/KDE).

### 5. Grant ydotool Permissions (if using)

```bash
sudo usermod -a -G input $USER
# Then log out and log back in
```

---

## File Structure

```
~/.config/
├── systemd/user/
│   └── clipboard-monitor.service
├── hypr/hyprland.conf (Hyprland)
├── sway/config (Sway)
└── kglobalshortcutsrc (KDE)
# (GNOME: GUI or gsettings - no config file needed)

~/.local/share/
├── cliphist/
│   └── history (SQLite or plaintext database)
└── clipboard-gnome-hotkey.log (if using GNOME daemon)

~/.local/bin/
├── clipboard-daemon
├── clipboard-select
└── gnome-clipboard-hotkey-daemon.sh (optional, for GNOME)
```

---

## Wayland-Specific Considerations

### 1. **Focus Handling**
- **Problem**: Apps may not accept focus when launcher opens
- **Solution**: Use `wofi --show=drun --lines=10 --insensitive` (runs in overlay mode)

### 2. **Permissions for ydotool**
- **Problem**: Virtual input device needs `/dev/uinput` access
- **Solution**: Add user to `input` group, set udev rules
- **Not needed**: If using compositor-native binding + clipboard copy

### 3. **Image Clipboard**
- **Limitation**: Wayland doesn't natively support image→text conversion like X11 `xclip`
- **Workaround**: 
  - Store image paths in history
  - Notify user and copy path instead
  - Or detect MIME type and handle appropriately

### 4. **History Persistence**
- **Problem**: Clipboards clear on app exit (Wayland spec)
- **Solution**: `cliphist` maintains independent history database
- **Edge case**: Very large clipboard items (images) may need size limits

### 5. **Multiple Seat/Display Support**
- **Problem**: Multiple Wayland displays may have separate clipboards
- **Solution**: Use `WAYLAND_DISPLAY` env var, but `cliphist` handles this automatically

---

## Hotkey Binding Reference

### Hyprland

```conf
# ~/.config/hypr/hyprland.conf
bind = SUPER, V, exec, ~/.local/bin/clipboard-select
```

### Sway

```conf
# ~/.config/sway/config
bindsym $mod+v exec ~/.local/bin/clipboard-select
```

### KDE Wayland

System Settings → Shortcuts & Gestures → Custom Shortcuts → New Global Shortcut:
- Trigger: `Meta+V`
- Action: `/home/$USER/.local/bin/clipboard-select`

### GNOME Wayland

**Option 1: GUI (easiest)**
- Settings → Keyboard → Custom Shortcuts → [+]
- Name: "Clipboard Manager"
- Command: `/home/$USER/.local/bin/clipboard-select`
- Shortcut: `Super+V`

**Option 2: Command Line**
```bash
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/']"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ name "Clipboard Manager"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ command "/home/$USER/.local/bin/clipboard-select"
gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ binding "Super_L+v"
```

---

## Implementation Files

We'll provide:

1. **00-IMPLEMENTATION-PLAN.md** (this file)
2. **01-INSTALL.sh** - Automated installation script
3. **02-clipboard-daemon.sh** - Background monitor service
4. **03-clipboard-select.sh** - Main menu selector (Super+V handler)
5. **04-clipboard-monitor.service** - Systemd service definition
6. **05-HYPRLAND-CONFIG.md** - Hyprland setup
7. **05-SWAY-CONFIG.md** - Sway setup
8. **05-KDE-WAYLAND-CONFIG.md** - KDE Wayland setup
9. **05-GNOME-WAYLAND-CONFIG.md** - GNOME Wayland setup (NEW)
10. **gnome-clipboard-hotkey-daemon.sh** - Optional GNOME hotkey daemon
11. **06-TROUBLESHOOTING.md** - Common issues & solutions
12. **07-WAYLAND-TECHNICAL-NOTES.md** - Technical deep-dive
13. **08-QUICK-REFERENCE.md** - Command cheat sheet
14. **09-COMPLETE-SETUP-GUIDE.md** - Step-by-step walkthrough
15. **README.md** - Full documentation

---

## Quick Start

```bash
# Download all files to ~/Documents/clipboard/
cd ~/Documents/clipboard/

# Run automated setup
bash 01-INSTALL.sh

# Start monitoring
systemctl --user start clipboard-monitor.service

# Test: Press Super+V
# (Or manually: ~/.local/bin/clipboard-select)
```

---

## Key Features

✅ **Global hotkey** - Works even when other apps focused  
✅ **Instant history** - Searchable menu  
✅ **No X11 required** - Pure Wayland  
✅ **Lightweight** - ~10MB total  
✅ **Persistent** - Survives reboots  
✅ **Automatic** - Runs as systemd user service  
✅ **Cross-compositor** - Works on Hyprland, Sway, KDE, GNOME, Cosmic, etc.  

---

## Potential Pitfalls & Solutions

| Issue | Cause | Fix |
|-------|-------|-----|
| Super+V doesn't work | Compositor config not reloaded | `hyprctl reload` or `swaymsg reload` |
| Paste doesn't work | App doesn't have focus | Use compositor keybinding, not ydotool |
| History empty | Service not running | `systemctl --user status clipboard-monitor` |
| Permission denied on `/dev/uinput` | User not in `input` group | Run `sudo usermod -a -G input $USER` |
| wofi/fuzzel not found | Wasn't installed | `sudo pacman -S wofi` |
| Very slow pasting | Image in clipboard | Cliphist can be configured to skip large items |

---

## Next Steps

1. Run `01-INSTALL.sh` to set up everything
2. Choose your compositor and apply the appropriate binding
3. Start the service: `systemctl --user enable --now clipboard-monitor.service`
4. Test with Super+V
5. Refer to `07-TROUBLESHOOTING.md` if issues arise


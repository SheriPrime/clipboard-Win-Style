# File Directory and Purpose Guide

Complete listing of all files provided in this clipboard manager implementation.

---

## Documentation Files

### [00-IMPLEMENTATION-PLAN.md](00-IMPLEMENTATION-PLAN.md)
**Purpose**: High-level architecture and implementation strategy
**Contains**:
- System architecture diagram
- Tool recommendations with rationale
- Step-by-step installation overview
- File structure overview
- Wayland-specific considerations
- Potential pitfalls and solutions
- Key features summary

**Read this first** to understand the overall design.

---

### [README.md](README.md)
**Purpose**: Main project documentation and user guide
**Contains**:
- Quick feature overview
- File directory listing
- 5-minute quick start
- Detailed setup by compositor (Hyprland, Sway, KDE)
- Common workflows
- Dependency explanations
- Wayland gotchas and solutions
- Troubleshooting quick reference
- Performance tips
- Integration examples

**Read this** after completing setup to understand full capabilities.

---

### [09-COMPLETE-SETUP-GUIDE.md](09-COMPLETE-SETUP-GUIDE.md)
**Purpose**: Step-by-step installation and configuration walkthrough
**Contains**:
- Prerequisites check
- Package installation commands
- Directory creation instructions
- Permission setup (ydotool group)
- Script file copying
- Systemd service configuration
- Compositor-specific hotkey setup (Hyprland, Sway, KDE)
- Complete testing procedure
- Troubleshooting setup issues
- Optional advanced configuration

**Follow this** for hands-on setup from start to finish.

---

### [08-QUICK-REFERENCE.md](08-QUICK-REFERENCE.md)
**Purpose**: Quick command reference and troubleshooting cheat sheet
**Contains**:
- Installation one-liner
- Hotkey setup by compositor (condensed)
- Common commands
- Troubleshooting table
- File locations
- Advanced config tweaks
- One-liner tests
- Quick fixes
- Performance tips

**Use this** during and after setup for quick lookups.

---

### [06-TROUBLESHOOTING.md](06-TROUBLESHOOTING.md)
**Purpose**: Comprehensive debugging and problem-solving guide
**Contains**:
- Issue: Hotkey doesn't work → Solutions by compositor
- Issue: Empty history → Diagnosis and fixes
- Issue: Paste doesn't work → xdotool/ydotool solutions
- Issue: Permission denied on /dev/uinput → Group management
- Issue: Launcher not found → Installation instructions
- Issue: Menu doesn't close → Fixes
- Issue: Slow pasting → Performance solutions
- Issue: Clipboard content mismatch → Clipboard types explanation
- Issue: Service crashes → Log analysis
- Issue: Works manually but not from hotkey → Environment variables
- Issue: Image in clipboard errors → Wayland limitations
- General debugging commands
- Getting help resources

**Refer to this** if you encounter any problems.

---

### [07-WAYLAND-TECHNICAL-NOTES.md](07-WAYLAND-TECHNICAL-NOTES.md)
**Purpose**: Deep technical understanding of Wayland clipboard and input
**Contains**:
- Wayland clipboard architecture (with diagrams)
- wl-clipboard vs X11 xclip comparison
- MIME types and clipboard content handling
- Virtual input devices (ydotool, xdotool) technical details
- Compositor-specific keybinding systems (Hyprland, Sway, KDE)
- Focus handling in Wayland
- Performance optimization techniques
- Security model and clipboard privacy
- Practical Wayland detection examples
- Detailed clipboard operations examples
- Troubleshooting Wayland-specific issues

**Read this** to understand Wayland deeply or for advanced customization.

---

### [05-HYPRLAND-CONFIG.md](05-HYPRLAND-CONFIG.md)
**Purpose**: Hyprland-specific configuration guide
**Contains**:
- Basic and advanced binding syntax
- Key name reference
- Configuration reload commands
- Debugging commands (hyprctl)
- Floating window examples
- Complete example config section

---

### [05-SWAY-CONFIG.md](05-SWAY-CONFIG.md)
**Purpose**: Sway-specific configuration guide
**Contains**:
- Basic and advanced binding syntax
- $mod variable explanation
- Configuration reload commands
- Floating and focus options
- Debugging commands (swaymsg)
- Complete example config section

---

### [05-KDE-WAYLAND-CONFIG.md](05-KDE-WAYLAND-CONFIG.md)
**Purpose**: KDE Plasma Wayland configuration guide
**Contains**:
- GUI method (System Settings step-by-step)
- Command-line configuration method
- Direct config file editing
- Wayland detection (ensuring you're on Wayland)
- Desktop file creation (alternative method)
- Debugging shortcuts in KDE
- Example kglobalshortcutsrc entry

---

### [05-GNOME-WAYLAND-CONFIG.md](05-GNOME-WAYLAND-CONFIG.md)
**Purpose**: GNOME Wayland configuration guide (NEW)
**Contains**:
- GUI setup via Settings (easiest)
- Command-line setup via dconf/gsettings
- Script-based automation
- Troubleshooting (shortcut not appearing, conflicts, etc.)
- GNOME-specific notes and advantages
- Key binding syntax reference
- dconf-editor GUI method
- Activities integration

---

## Script Files

### [02-clipboard-daemon.sh](02-clipboard-daemon.sh)
**Purpose**: Background monitor service that maintains clipboard history
**Functions**:
- Watches for clipboard changes
- Stores each item using cliphist
- Monitors both regular and primary clipboard
- Health-checks and restarts on crash

**Where to copy**: `~/.local/bin/clipboard-daemon`
**How to run**: Via systemd service (auto-runs in background)

**Optimized version**: [clipboard-daemon-optimized.sh](clipboard-daemon-optimized.sh)
- Better error handling
- Configurable parameters
- Improved logging

---

### [03-clipboard-select.sh](03-clipboard-select.sh)
**Purpose**: Menu selector triggered by Super+V hotkey
**Functions**:
- Shows wofi/fuzzel menu with clipboard history
- Allows search and arrow-key navigation
- Copies selected item to clipboard
- Auto-pastes with xdotool/ydotool or notifies user

**Where to copy**: `~/.local/bin/clipboard-select`
**How to run**: Bound to hotkey (e.g., Super+V)

**Optimized version**: [clipboard-select-optimized.sh](clipboard-select-optimized.sh)
- Cleaner code structure
- Better error handling
- Configurable paste method

---

### [gnome-clipboard-hotkey-daemon.sh](gnome-clipboard-hotkey-daemon.sh)
**Purpose**: Optional global hotkey listener for GNOME (fallback if Settings shortcuts don't work)
**Functions**:
- Monitors for Super+V key press globally
- Launches clipboard selector when triggered
- Useful if GNOME Settings keybindings don't respond
- Runs as separate background daemon

**Where to copy**: `~/.local/bin/gnome-clipboard-hotkey-daemon.sh`
**How to run**: Via systemd service or manually
**When to use**: Only if GNOME Settings approach doesn't work
**Note**: Most users won't need this - GNOME Settings works fine in most cases

---

### [01-INSTALL.sh](01-INSTALL.sh)
**Purpose**: Automated installer script
**Functions**:
- Installs all required packages via pacman
- Creates necessary directories
- Sets up ydotool permissions
- Enables systemd service

**How to run**: `bash 01-INSTALL.sh`

**Note**: This is a basic installer. For auto-detection of your DE and automatic hotkey binding, use **SMART-INSTALL.sh** instead.

---

### [SMART-INSTALL.sh](SMART-INSTALL.sh) (RECOMMENDED)
**Purpose**: Intelligent auto-detecting installer
**Features**:
- ✅ **Auto-detects your desktop environment** (Hyprland, Sway, KDE, GNOME, Cosmic)
- ✅ Installs all packages
- ✅ Creates directories
- ✅ Backs up existing config files
- ✅ **Automatically adds hotkey binding** to your config
- ✅ Sets up GNOME shortcuts via gsettings (if applicable)
- ✅ Enables systemd service
- ✅ Tests everything
- ✅ Shows clear status output

**How to run**: 
```bash
chmod +x SMART-INSTALL.sh
./SMART-INSTALL.sh
```

**When to use**: Use this for 95% of users - it handles everything automatically!

📖 See [SMART-INSTALL-GUIDE.md](SMART-INSTALL-GUIDE.md) for details

---

## Configuration Files

### [04-clipboard-monitor.service](04-clipboard-monitor.service)
**Purpose**: Systemd user service definition
**Contains**:
- Service metadata
- ExecStart command
- Restart policy
- Install target (graphical-session.target)

**Where to copy**: `~/.config/systemd/user/clipboard-monitor.service`

**Usage**:
```bash
systemctl --user enable clipboard-monitor.service
systemctl --user start clipboard-monitor.service
systemctl --user status clipboard-monitor.service
```

---

## How to Use These Files

### For First-Time Setup

1. **Start with**: [09-COMPLETE-SETUP-GUIDE.md](09-COMPLETE-SETUP-GUIDE.md)
   - Follow it step-by-step
   - Copy files as instructed
   - Configure your compositor

2. **Reference while setting up**: [08-QUICK-REFERENCE.md](08-QUICK-REFERENCE.md)
   - Quick command lookups
   - Troubleshooting tables

3. **If you hit problems**: [06-TROUBLESHOOTING.md](06-TROUBLESHOOTING.md)
   - Search for your issue
   - Follow diagnostic steps
   - Apply solutions

### For Understanding the System

1. **Architecture overview**: [00-IMPLEMENTATION-PLAN.md](00-IMPLEMENTATION-PLAN.md)
2. **How it all works**: [README.md](README.md)
3. **Wayland deep dive**: [07-WAYLAND-TECHNICAL-NOTES.md](07-WAYLAND-TECHNICAL-NOTES.md)

### For Compositor-Specific Setup

- **Hyprland**: [05-HYPRLAND-CONFIG.md](05-HYPRLAND-CONFIG.md)
- **Sway**: [05-SWAY-CONFIG.md](05-SWAY-CONFIG.md)
- **KDE Wayland**: [05-KDE-WAYLAND-CONFIG.md](05-KDE-WAYLAND-CONFIG.md)

---

## Quick File References

### Essential Files to Copy

```
FROM (~/Documents/clipboard/)           TO (~/)
─────────────────────────────────────  ──────────────────────────
02-clipboard-daemon.sh                 → .local/bin/clipboard-daemon
03-clipboard-select.sh                 → .local/bin/clipboard-select
04-clipboard-monitor.service           → .config/systemd/user/
```

### Configuration File Locations

```
ACTION                  FILE
─────────────────────  ───────────────────────────────────
Hyprland hotkey        ~/.config/hypr/hyprland.conf
Sway hotkey            ~/.config/sway/config
KDE shortcuts          ~/.config/kglobalshortcutsrc (or GUI)
Systemd service        ~/.config/systemd/user/clipboard-monitor.service
Clipboard history      ~/.local/share/cliphist/
Scripts location       ~/.local/bin/
```

---

## Dependencies Summary

### System Packages (via pacman)

| Package | Purpose |
|---------|---------|
| `wl-clipboard` | Wayland clipboard CLI tools |
| `cliphist` | Clipboard history manager |
| `wofi` | Launcher/menu UI |
| `xdotool` | Keyboard input simulator (primary) |
| `ydotool` | Virtual input device (fallback) |
| `xclip` | Additional clipboard utilities |
| `systemd` | User services (comes with Arch) |

### Tools Used (already mentioned in docs)

- `wl-copy` / `wl-paste` (from wl-clipboard)
- `cliphist` (clipboard history)
- `wofi` or `fuzzel` (menu)
- `xdotool` or `ydotool` (input)

---

## Size and Performance

| File | Size | Purpose |
|------|------|---------|
| 02-clipboard-daemon.sh | ~2 KB | Background monitor |
| 03-clipboard-select.sh | ~3 KB | Menu selector |
| 04-clipboard-monitor.service | ~0.3 KB | Systemd config |
| All docs | ~300 KB | Documentation |
| **Total** | **~10 MB** | All with dependencies |

**Memory usage**:
- Daemon process: 2-5 MB
- Menu (when open): 10-20 MB (transient)
- History database: 100 KB - 5 MB (depending on items)

---

## Version History

- **v1.0** (May 2026): Initial implementation
  - Basic clipboard history
  - wofi/fuzzel support
  - Hyprland, Sway, KDE support
  - Systemd service
  - Complete documentation

---

## License

These files are provided as-is for personal use. Modify and redistribute freely.

---

## Getting Help

1. **Quick answers**: [08-QUICK-REFERENCE.md](08-QUICK-REFERENCE.md)
2. **Setup help**: [09-COMPLETE-SETUP-GUIDE.md](09-COMPLETE-SETUP-GUIDE.md)
3. **Troubleshooting**: [06-TROUBLESHOOTING.md](06-TROUBLESHOOTING.md)
4. **Technical deep-dive**: [07-WAYLAND-TECHNICAL-NOTES.md](07-WAYLAND-TECHNICAL-NOTES.md)
5. **Architecture overview**: [00-IMPLEMENTATION-PLAN.md](00-IMPLEMENTATION-PLAN.md)


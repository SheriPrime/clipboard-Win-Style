# START HERE - Wayland Clipboard Manager for Arch Linux

Welcome! This is your complete clipboard manager setup package. Let's get you started.

---

## What You're Getting

A **Windows-style clipboard manager** that:
- ✅ Runs on Wayland (Hyprland, Sway, KDE, any compositor)
- ✅ Keeps history of everything you copy
- ✅ Opens with **Super+V** (or your chosen key)
- ✅ Lets you search and paste from history instantly
- ✅ Works globally (in any application)
- ✅ No X11 dependencies
- ✅ Lightweight (~10MB total)

---

## What's in This Directory?

```
~/Documents/clipboard/

📄 START-HERE.md                     ← You are here
📄 README.md                         ← Full documentation
📄 09-COMPLETE-SETUP-GUIDE.md       ← Step-by-step setup (FOLLOW THIS)
📄 08-QUICK-REFERENCE.md            ← Quick commands & troubleshooting
📄 06-TROUBLESHOOTING.md            ← Debug guide if problems arise

📄 00-IMPLEMENTATION-PLAN.md        ← Architecture overview
📄 07-WAYLAND-TECHNICAL-NOTES.md    ← Technical deep-dive
📄 FILE-DIRECTORY.md                ← File reference guide

📁 Scripts (copy these to ~/.local/bin/)
   ├── 01-INSTALL.sh               (Automated installer)
   ├── 02-clipboard-daemon.sh      (Background monitor)
   ├── 03-clipboard-select.sh      (Menu selector)
   ├── clipboard-daemon-optimized.sh    (Improved version)
   └── clipboard-select-optimized.sh    (Improved version)

📁 Configuration Files
   ├── 04-clipboard-monitor.service      (Copy to ~/.config/systemd/user/)
   ├── 05-HYPRLAND-CONFIG.md             (If using Hyprland)
   ├── 05-SWAY-CONFIG.md                 (If using Sway)
   └── 05-KDE-WAYLAND-CONFIG.md          (If using KDE Wayland)
```

---

## Quick Start (5 Minutes)

### Fastest Method - Auto-Detect (Recommended!)

```bash
cd ~/Documents/clipboard/
chmod +x SMART-INSTALL.sh
./SMART-INSTALL.sh
```

**That's it!** The smart installer will:
- ✅ Detect your desktop environment (Hyprland, Sway, KDE, GNOME, etc.)
- ✅ Install packages
- ✅ Copy scripts
- ✅ Add hotkey binding automatically
- ✅ Set up GNOME shortcuts (if needed)
- ✅ Enable the service
- ✅ Test everything

Done in ~2 minutes! 🚀

📖 See [SMART-INSTALL-GUIDE.md](SMART-INSTALL-GUIDE.md) for details

---

### Manual Method (If You Prefer Control)

If you want to set things up manually (more control, step-by-step):

Follow [09-COMPLETE-SETUP-GUIDE.md](09-COMPLETE-SETUP-GUIDE.md) for detailed step-by-step instructions.

---

## Need More Details?

- **Step-by-step walkthrough**: Read [09-COMPLETE-SETUP-GUIDE.md](09-COMPLETE-SETUP-GUIDE.md)
- **How it works**: Read [README.md](README.md)
- **Quick commands**: See [08-QUICK-REFERENCE.md](08-QUICK-REFERENCE.md)
- **Something broken**: Check [06-TROUBLESHOOTING.md](06-TROUBLESHOOTING.md)
- **Technical details**: See [07-WAYLAND-TECHNICAL-NOTES.md](07-WAYLAND-TECHNICAL-NOTES.md)

---

## How to Use It

**After everything is set up:**

1. **Copy something** (Ctrl+C or use `wl-copy`)
2. **Press Super+V** (or your configured hotkey)
3. **Select from the menu** (arrow keys + Enter)
4. **It automatically pastes** ✨

The item is copied to clipboard and auto-pasted using Ctrl+V.

---

## Troubleshooting

### Hotkey doesn't work?

**For Hyprland:**
```bash
hyprctl reload
```

**For Sway:**
```bash
swaymsg reload
```

### Paste doesn't work?

```bash
# Check if xdotool is installed
which xdotool

# If not:
sudo pacman -S xdotool
```

### Permission denied?

```bash
# Check if you're in input group
groups | grep input

# If not, run this (and log out/in):
sudo usermod -a -G input $USER
```

### History is empty?

```bash
# Check if service is running
systemctl --user status clipboard-monitor.service

# If not, start it:
systemctl --user start clipboard-monitor.service
```

---

## What's Happening Behind the Scenes?

```
┌─────────────────────────────────┐
│ You press Super+V               │
└──────────────┬──────────────────┘
               │
               ↓
    ┌──────────────────────┐
    │ Clipboard History    │
    │ Menu Appears         │
    │ (wofi/fuzzel)        │
    └──────────┬───────────┘
               │
    ┌──────────▼──────────┐
    │ You select an item  │
    │ (arrow keys + Enter)│
    └──────────┬──────────┘
               │
    ┌──────────▼──────────────┐
    │ Item copied to          │
    │ clipboard (wl-copy)     │
    └──────────┬──────────────┘
               │
    ┌──────────▼──────────────┐
    │ Auto-paste (Ctrl+V)     │
    │ via xdotool            │
    └──────────┬──────────────┘
               │
    ┌──────────▼──────────────┐
    │ Text appears in app     │
    │ you were using          │
    └─────────────────────────┘
```

The **clipboard-daemon** runs in the background:
- Monitors clipboard changes (wl-paste --watch)
- Stores each item in local database (cliphist)
- Survives app restarts and reboots

---

## Key Commands You'll Need

```bash
# View clipboard history
cliphist list

# Clear history
rm ~/.local/share/cliphist/*

# Restart the service
systemctl --user restart clipboard-monitor.service

# View service status
systemctl --user status clipboard-monitor.service

# View service logs
journalctl --user-unit=clipboard-monitor.service -f

# Test manually
echo "test" | wl-copy && ~/.local/bin/clipboard-select
```

---

## Important Notes

### For Arch Linux Wayland Users

✅ **This is designed for Wayland**, not X11
- If you're on X11 (using X Server), this won't work
- Check: `echo $WAYLAND_DISPLAY` should show "wayland-0"

✅ **Works with any Wayland compositor**
- Hyprland, Sway, KDE Wayland, Cosmic, etc.
- Just modify the hotkey binding for your compositor

✅ **No root access needed**
- Runs as your user
- All data stored in your home directory
- Only needs `sudo` for initial package install and group management

### Security Notes

⚠️ **Your clipboard history is stored locally**
- Anyone with access to your computer can read it
- Includes everything you copy: passwords, API keys, private text
- **Solution**: Lock your computer when away, clear history after sensitive copies

---

## Next Steps

1. **If you're ready to set up**: Follow [09-COMPLETE-SETUP-GUIDE.md](09-COMPLETE-SETUP-GUIDE.md)
2. **If you have questions**: Check [08-QUICK-REFERENCE.md](08-QUICK-REFERENCE.md)
3. **If something breaks**: Read [06-TROUBLESHOOTING.md](06-TROUBLESHOOTING.md)
4. **If you want to understand how it works**: See [README.md](README.md)
5. **If you need technical details**: Read [07-WAYLAND-TECHNICAL-NOTES.md](07-WAYLAND-TECHNICAL-NOTES.md)

---

## Support Resources

**Inside this directory:**
- Documentation files (*.md)
- Scripts ready to use
- Configuration examples
- Troubleshooting guide

**Online:**
- Arch Linux Wiki: https://wiki.archlinux.org/
- Wayland docs: https://wayland.freedesktop.org/
- Tool repos:
  - cliphist: https://github.com/sentriz/cliphist
  - wofi: https://github.com/FreaxW/wofi
  - wl-clipboard: https://github.com/bugaevc/wl-clipboard

---

## You're All Set!

Now you have everything you need. Choose your next step:

- **[→ Follow the step-by-step guide](09-COMPLETE-SETUP-GUIDE.md)** (Recommended)
- **[→ See the quick reference](08-QUICK-REFERENCE.md)**
- **[→ Read full documentation](README.md)**
- **[→ View all files](FILE-DIRECTORY.md)**

---

## Questions?

Everything is documented. Use search within these files:
- Find by filename: Check [FILE-DIRECTORY.md](FILE-DIRECTORY.md)
- Find by topic: Look through [README.md](README.md) or [06-TROUBLESHOOTING.md](06-TROUBLESHOOTING.md)
- Command reference: [08-QUICK-REFERENCE.md](08-QUICK-REFERENCE.md)

Enjoy your new clipboard manager! 🎉


# Complete Setup Guide - Wayland Clipboard Manager

Follow this step-by-step guide to get your clipboard manager up and running on Arch Linux with Wayland.

---

## Prerequisites

- **OS**: Arch Linux
- **Desktop**: Any Wayland compositor (Hyprland, Sway, KDE Wayland, Cosmic, etc.)
- **Permissions**: Ability to run `sudo` (for pacman and group management)
- **Time**: ~10 minutes

**Verify you're running Wayland:**
```bash
echo $WAYLAND_DISPLAY
# Should show something like "wayland-0"
# If empty, you're on X11
```

---

## Step 1: Install Required Packages

```bash
sudo pacman -S --needed \
    wl-clipboard \
    cliphist \
    wofi \
    xdotool \
    ydotool \
    xclip
```

**What each package does:**
- `wl-clipboard`: Wayland clipboard utilities (wl-copy, wl-paste)
- `cliphist`: Clipboard history manager
- `wofi`: Lightweight launcher for menu
- `xdotool`: Keyboard input simulation (primary method)
- `ydotool`: Virtual input device (fallback)
- `xclip`: Additional clipboard utilities

**Verification:**
```bash
# All should be found
which wl-copy cliphist wofi xdotool
```

---

## Step 2: Create Necessary Directories

```bash
# Create directories for scripts and history
mkdir -p ~/.local/bin
mkdir -p ~/.config/systemd/user
mkdir -p ~/.local/share/cliphist
mkdir -p ~/.local/share/clipboard-scripts

# Verify they were created
ls -la ~/.local/bin
ls -la ~/.config/systemd/user
ls -la ~/.local/share/cliphist
```

---

## Step 3: Set Up Permissions for ydotool

The ydotool package needs access to `/dev/uinput` for simulating input.

### Add yourself to the `input` group

```bash
# Add your user to the input group
sudo usermod -a -G input $USER

# Verify it worked
groups $USER
# You should see "input" in the list

# IMPORTANT: Log out completely and log back in
# (Not just close the terminal - fully logout from your desktop)
```

**Why full logout is needed:** Group membership changes only take effect after re-authentication.

**Verify it worked (after login):**
```bash
# Test that ydotool can now access /dev/uinput
ydotool key ctrl+v
# This should execute without permission errors
```

---

## Step 4: Copy Script Files

Copy the main scripts to the right locations:

```bash
# Copy daemon script
cp ~/Documents/clipboard/02-clipboard-daemon.sh ~/.local/bin/clipboard-daemon
chmod +x ~/.local/bin/clipboard-daemon

# Copy menu selector script
cp ~/Documents/clipboard/03-clipboard-select.sh ~/.local/bin/clipboard-select
chmod +x ~/.local/bin/clipboard-select

# Or use the optimized versions:
cp ~/Documents/clipboard/clipboard-daemon-optimized.sh ~/.local/bin/clipboard-daemon
cp ~/Documents/clipboard/clipboard-select-optimized.sh ~/.local/bin/clipboard-select

# Verify they're executable
ls -la ~/.local/bin/clipboard-{daemon,select}
# Should show "rwxr-xr-x" permissions
```

---

## Step 5: Set Up Systemd User Service

The clipboard daemon runs as a systemd user service, staying active in the background.

### Copy the service file

```bash
# Copy service definition
cp ~/Documents/clipboard/04-clipboard-monitor.service \
   ~/.config/systemd/user/

# Verify
ls -la ~/.config/systemd/user/clipboard-monitor.service
```

### Reload systemd and enable service

```bash
# Tell systemd about the new service
systemctl --user daemon-reload

# Enable it to start at login
systemctl --user enable clipboard-monitor.service

# Start it now
systemctl --user start clipboard-monitor.service

# Verify it's running
systemctl --user status clipboard-monitor.service
# Should show "active (running)"
```

### Test the service

```bash
# Copy something to clipboard
echo "Hello Clipboard!" | wl-copy

# Check if it was stored in history
cliphist list | head -1

# View the service logs
journalctl --user-unit=clipboard-monitor.service -n 10
```

---

## Step 6: Configure Your Compositor

Add the Super+V hotkey binding to your compositor. Choose one:

### For Hyprland

1. Open `~/.config/hypr/hyprland.conf`

2. Find the `# Binds` section (or add a new one)

3. Add this line:
   ```conf
   bind = SUPER, V, exec, ~/.local/bin/clipboard-select
   ```

4. Save and reload Hyprland:
   ```bash
   hyprctl reload
   ```

5. Verify the binding is registered:
   ```bash
   hyprctl binds | grep -i clipboard
   ```

**Example config section:**
```conf
# Hyprland keybinds

# Standard bindings
bind = SUPER, T, exec, kitty
bind = SUPER, Q, killactive

# Clipboard manager (add this)
bind = SUPER, V, exec, ~/.local/bin/clipboard-select

# More bindings...
bind = SUPER, D, exec, wofi --show=run
```

---

### For Sway

1. Open `~/.config/sway/config`

2. Find the `# Keybindings` section (or add a new one)

3. Add this line:
   ```conf
   bindsym $mod+v exec ~/.local/bin/clipboard-select
   ```

4. Save and reload Sway:
   ```bash
   swaymsg reload
   # Or press your reload hotkey (default: $mod+Shift+C)
   ```

5. Verify the binding:
   ```bash
   swaymsg -t get_binds | grep -i clipboard
   ```

**Example config section:**
```conf
# Define modifiers
set $mod Mod4

# Sway keybindings

# Window management
bindsym $mod+Return exec alacritty
bindsym $mod+q kill

# Launcher
bindsym $mod+d exec wofi --show=run

# Clipboard manager (add this)
bindsym $mod+v exec ~/.local/bin/clipboard-select
```

---

### For GNOME Wayland

GNOME uses Settings instead of a config file, making it very straightforward.

**Option A: GUI Setup (Recommended)**

1. **Open Settings**
   - Click Activities (top-left) or press Super
   - Search for "Settings"
   - Open "Settings" application

2. **Navigate to Keyboard**
   - In the sidebar, look for "Keyboard"
   - Click "Keyboard"

3. **Add Custom Shortcut**
   - Scroll to "Custom Shortcuts" section
   - Click the **"+"** button

4. **Configure the Shortcut**
   - **Name**: "Clipboard Manager"
   - **Command**: `/home/$USERNAME/.local/bin/clipboard-select`
     (Replace `$USERNAME` with your username, e.g., `/home/sheri/.local/bin/clipboard-select`)
   - **Shortcut**: Leave blank, then click in the field and press `Super+V`
   - Click "Add"

5. **Verify**
   - The shortcut should now be in your custom shortcuts list
   - Test by pressing `Super+V`

**Option B: Command Line Setup**

If you prefer the terminal, run these commands (replace `sheri` with your username):

```bash
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings \
  "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/']"

gsettings set \
  org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
  name "Clipboard Manager"

gsettings set \
  org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
  command "/home/sheri/.local/bin/clipboard-select"

gsettings set \
  org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
  binding "Super_L+v"
```

**If Super+V conflicts with another shortcut:**
- Go to Settings → Keyboard
- Find the conflicting shortcut
- Either change that one or use a different combo (e.g., `Super+Shift+V`)

---

### For KDE Wayland

KDE uses a GUI for shortcuts, which is easier:

1. **Open System Settings**
   - Click Activities (top-left)
   - Search "Settings" or press Super and type "settings"
   - Click "System Settings"

2. **Navigate to Shortcuts**
   - In System Settings sidebar: Shortcuts → Custom Shortcuts

3. **Create New Shortcut**
   - Click "Create New"
   - Fill in:
     - **Description**: "Clipboard Manager"
     - **Action**: `/home/$USER/.local/bin/clipboard-select`
       (Replace `$USER` with your actual username, e.g., `/home/sheri/...`)
     - **Trigger**: Click the button and press `Meta+V` (or your preferred combo)
   - Click "Save"

4. **Apply Changes**
   - You may need to log out and back in
   - Or restart KDE: `kquitapp5 plasmashell && kstart5 plasmashell &`

5. **Verify**
   - Check that the shortcut appears in the list
   - Test by pressing Meta+V

**Manual method (if GUI doesn't work):**

Edit `~/.config/kglobalshortcutsrc` and add:
```ini
[clipboard-manager]
Activate=Meta+V
```

Then restart KDE Plasma.

---

## Step 7: Test Everything

Now that everything is set up, test it:

### 1. Copy something to clipboard
```bash
echo "Test Item" | wl-copy
# Or use Ctrl+C to copy from an app
```

### 2. Check that it was stored
```bash
cliphist list | head -1
# Should show an entry
```

### 3. Press Super+V (or your configured hotkey)

The clipboard menu should appear showing:
- Your recent clipboard items
- Search field at the top (if using wofi)
- Arrow keys to navigate
- Enter to select
- Esc to cancel

### 4. Select an item

The item should:
1. Appear in the menu
2. Be automatically copied to your clipboard when selected
3. Be automatically pasted into the focused application (Ctrl+V)

### 5. Verify it worked

The selected text should appear in your application.

---

## Step 8: Verify Service Auto-Start

Test that the service will restart when you next log in:

```bash
# Stop the service
systemctl --user stop clipboard-monitor.service

# Verify it's stopped
systemctl --user status clipboard-monitor.service
# Should show "inactive"

# Log out and log back in
# (Or manually start it)
systemctl --user start clipboard-monitor.service

# Verify it restarted
systemctl --user status clipboard-monitor.service
# Should show "active (running)" again
```

---

## Troubleshooting Setup

### Issue: Package not found

```bash
# Update package lists
sudo pacman -Syu

# Try installing again
sudo pacman -S wl-clipboard cliphist wofi xdotool
```

### Issue: Permission denied on ~/.local/bin/clipboard-*

```bash
# Fix permissions
chmod +x ~/.local/bin/clipboard-daemon
chmod +x ~/.local/bin/clipboard-select

# Verify
ls -la ~/.local/bin/clipboard-*
# Should show "rwxr-xr-x" or similar with x
```

### Issue: Group changes didn't take effect

```bash
# You must log out completely, not just close terminal

# Or apply immediately:
newgrp input
ydotool key ctrl+v  # Should work now without reboot

# Verify group membership
groups | grep input
```

### Issue: Service won't start

```bash
# Check the error
systemctl --user status clipboard-monitor.service

# View detailed logs
journalctl --user-unit=clipboard-monitor.service -n 20

# Check if script is executable
ls -la ~/.local/bin/clipboard-daemon
chmod +x ~/.local/bin/clipboard-daemon

# Reload systemd
systemctl --user daemon-reload

# Try starting again
systemctl --user start clipboard-monitor.service
```

### Issue: Hotkey doesn't work

**For Hyprland:**
```bash
# Reload config
hyprctl reload

# Check if binding registered
hyprctl binds | grep -i clipboard

# View logs
tail ~/.cache/hyprland/latest.log | grep -i bind
```

**For Sway:**
```bash
# Reload config
swaymsg reload

# Check if binding registered
swaymsg -t get_binds | grep -i clipboard
```

**For KDE:**
```bash
# Restart KDE
kquitapp5 plasmashell && kstart5 plasmashell &
```

---

## Optional: Advanced Configuration

### Change history limit

Edit `~/.local/bin/clipboard-daemon` and change:
```bash
MAX_ITEMS=100  # Change to desired number
```

### Use faster launcher (fuzzel)

Install fuzzel:
```bash
sudo pacman -S fuzzel
```

Edit `~/.local/bin/clipboard-select` and change:
```bash
LAUNCHER="fuzzel"
```

### Disable auto-paste

Edit `~/.local/bin/clipboard-select` and modify the `paste_item()` function to just notify instead of paste.

### Clear history regularly

Add to your crontab:
```bash
crontab -e
# Add line:
0 0 * * 0 rm -f ~/.local/share/cliphist/*
# (Clears history every Sunday at midnight)
```

---

## What to Do Next

1. **Use it!** Press Super+V whenever you want to paste from history
2. **Customize** if needed (see [README.md](README.md))
3. **Monitor** with: `journalctl --user-unit=clipboard-monitor.service -f`
4. **Report issues** if you hit problems (see [06-TROUBLESHOOTING.md](06-TROUBLESHOOTING.md))

---

## Common Issues After Setup

| Issue | Solution |
|-------|----------|
| History empty after reboot | Service might not have started. Check: `systemctl --user status clipboard-monitor.service` |
| Hotkey works but menu doesn't appear | Check wofi/fuzzel is installed: `which wofi fuzzel` |
| Paste doesn't work | Verify xdotool: `which xdotool` and `xdotool key ctrl+v` |
| Service keeps crashing | Check logs: `journalctl --user-unit=clipboard-monitor.service` |
| Permission denied errors | Did you log out after `usermod`? Must fully logout/login. |

---

## Next Steps

- See [README.md](README.md) for overview
- See [06-TROUBLESHOOTING.md](06-TROUBLESHOOTING.md) for detailed debugging
- See [07-WAYLAND-TECHNICAL-NOTES.md](07-WAYLAND-TECHNICAL-NOTES.md) for technical details
- See [08-QUICK-REFERENCE.md](08-QUICK-REFERENCE.md) for command reference


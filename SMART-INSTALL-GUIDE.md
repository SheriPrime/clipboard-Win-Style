# SMART-INSTALL.sh - Automatic Setup Guide

**One-command installation that auto-detects your desktop environment and configures everything.**

## What It Does

The smart installer automatically:

✅ Detects your Wayland desktop environment (Hyprland, Sway, KDE, GNOME, Cosmic)  
✅ Installs all required packages via pacman  
✅ Creates necessary directories  
✅ Copies scripts to the right locations  
✅ Backs up your existing config files  
✅ **Adds the hotkey binding automatically** to your config  
✅ Sets up GNOME shortcuts via gsettings (if on GNOME)  
✅ Enables and starts the systemd service  
✅ Tests everything to make sure it works  
✅ Shows a summary with next steps  

## Usage

```bash
cd ~/Documents/clipboard/
chmod +x SMART-INSTALL.sh
./SMART-INSTALL.sh
```

That's it! Everything else is automatic.

## What Gets Configured Automatically

### Hyprland
- Adds `bind = SUPER, V, exec, ~/.local/bin/clipboard-select` to `~/.config/hypr/hyprland.conf`
- Backs up your existing config
- Automatically reloads Hyprland

### Sway
- Adds `bindsym $mod+v exec ~/.local/bin/clipboard-select` to `~/.config/sway/config`
- Backs up your existing config
- Automatically reloads Sway

### KDE Wayland
- Uses `kwriteconfig5` to set the global shortcut
- Creates `[clipboard-manager]` section in `~/.config/kglobalshortcutsrc`
- Sets `Activate=Meta+V`

### GNOME Wayland
- Uses `gsettings` to configure custom keyboard shortcut
- Sets up: Name, Command, and Binding automatically
- No manual config file editing needed

### Cosmic (GNOME fork)
- Provides manual instructions (Cosmic has different shortcut system)

## Output

The script provides colored, clear output:

```
=== Wayland Clipboard Manager - Smart Installer ===

=== Detecting Desktop Environment ===
ℹ XDG_CURRENT_DESKTOP: Hyprland
ℹ XDG_SESSION_TYPE: wayland
✓ Detected: HYPRLAND

=== Installing Required Packages ===
✓ Packages installed

=== Creating Directories ===
✓ Directories created

=== Copying Scripts ===
✓ Copied clipboard-daemon
✓ Copied clipboard-select
✓ Copied systemd service

=== Setting Up Permissions ===
✓ Already in input group

=== Configuring Hotkey Binding ===
ℹ Configuring Hyprland hotkey...
✓ Added hotkey binding to hyprland.conf
ℹ Reloading Hyprland...
✓ Reloaded

=== Enabling Systemd Service ===
✓ Service enabled and started
✓ Service is running

=== Testing Setup ===
✓ clipboard-daemon is executable
✓ clipboard-select is executable
✓ Clipboard (wl-copy/wl-paste) working
✓ cliphist is installed
✓ Clipboard monitor service is running

=== Installation Complete! ===
...
```

## What Happens If...

### Your config file doesn't exist
The script will warn you and provide manual instructions for what to add.

### The hotkey is already configured
The script detects this and skips adding it again.

### You're not in the `input` group
The script adds you automatically and warns you to log out/in.

### Service fails to start
The script shows an error and tells you how to check the logs.

## Backing Up Your Config

The script automatically backs up your config files before modifying them:

```bash
# Backup location (with timestamp):
~/.config/hypr/hyprland.conf.backup.1715161234
~/.config/sway/config.backup.1715161234
~/.config/kglobalshortcutsrc.backup.1715161234
```

## If You Need to Restore a Backup

```bash
# Example for Hyprland:
cp ~/.config/hypr/hyprland.conf.backup.TIMESTAMP ~/.config/hypr/hyprland.conf
hyprctl reload
```

## What If Your DE Isn't Detected?

If the script can't detect your desktop environment, it will:
1. Warn you that setup is generic
2. Still install packages and copy scripts
3. Ask you to manually add the hotkey binding
4. Tell you the command to add: `~/.local/bin/clipboard-select`

## Troubleshooting

### "Not running Wayland"
You're on X11. The script will ask if you want to continue anyway. You probably don't want to - this is Wayland-only.

### "Permission denied" when running script
```bash
chmod +x SMART-INSTALL.sh
./SMART-INSTALL.sh
```

### Script asks for sudo password
This is expected for:
1. Package installation (pacman)
2. Adding you to the input group

### After running, hotkey doesn't work
1. Did you get the "log out and log in" warning? Do that.
2. Try reloading your compositor:
   - Hyprland: `hyprctl reload`
   - Sway: `swaymsg reload`
3. Check the logs: `journalctl --user-unit=clipboard-monitor.service -f`

## Comparing Install Methods

| Method | Time | Manual Steps | Automatic |
|--------|------|--------------|-----------|
| **Manual** (01-INSTALL.sh) | 10+ min | Many | No |
| **Smart** (SMART-INSTALL.sh) | 2 min | None | Yes ✓ |

## Next After Installation

1. **Test it:**
   ```bash
   echo "test" | wl-copy
   # Press Super+V
   ```

2. **Monitor the service:**
   ```bash
   systemctl --user status clipboard-monitor.service
   ```

3. **View your clipboard history:**
   ```bash
   cliphist list
   ```

4. **Check service logs:**
   ```bash
   journalctl --user-unit=clipboard-monitor.service -f
   ```

## Uninstalling

The smart installer doesn't add complex hooks, so uninstalling is straightforward:

```bash
# Stop service
systemctl --user stop clipboard-monitor.service
systemctl --user disable clipboard-monitor.service

# Remove scripts
rm ~/.local/bin/clipboard-daemon ~/.local/bin/clipboard-select

# Remove service file
rm ~/.config/systemd/user/clipboard-monitor.service
systemctl --user daemon-reload

# Remove hotkey binding from your config (if you want)
# Hyprland: Remove the "bind = SUPER, V..." line from ~/.config/hypr/hyprland.conf
# Sway: Remove the "bindsym $mod+v..." line from ~/.config/sway/config
# KDE: Remove the [clipboard-manager] section from ~/.config/kglobalshortcutsrc
# GNOME: Run: gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "[]"

# Remove history (optional)
rm -rf ~/.local/share/cliphist/
```

## Questions?

- **How do I know it worked?** → Look for the green checkmarks ✓ in the output
- **Is my config file modified?** → Yes, but backed up automatically
- **Can I run it twice?** → Yes! It's safe. It detects existing configs and skips them.
- **What if I run it on different DEs?** → It will auto-detect and configure for the new one

Enjoy your clipboard manager! 🎉

# GNOME Wayland - Clipboard Manager Setup

GNOME Wayland works great with the clipboard manager! Just use GNOME Settings instead of a config file.

---

## Option 1: GUI Setup (Recommended for GNOME Users)

### Step-by-Step

1. **Open Settings**
   - Click Activities (top-left) or press Super
   - Search "Settings"
   - Open Settings application

2. **Navigate to Keyboard**
   - Sidebar → Search for "Keyboard"
   - Click "Keyboard"

3. **Go to Custom Shortcuts**
   - Scroll down to find "Custom Shortcuts" section
   - Click the "**+**" button to add new shortcut

4. **Configure the Shortcut**
   - **Name**: "Clipboard Manager"
   - **Command**: `/home/$USERNAME/.local/bin/clipboard-select`
     - Replace `$USERNAME` with your actual username (e.g., `/home/sheri/...`)
   - **Shortcut**: Leave blank first, then click the field
   - **Set Trigger**: Press the key combination `Super+V`

5. **Save**
   - The shortcut should now appear in the list
   - Test by pressing `Super+V`

### Visual Summary
```
Settings → Keyboard → Custom Shortcuts → [+] 
→ Name: Clipboard Manager
→ Command: /home/$USER/.local/bin/clipboard-select
→ Shortcut: Super+V
→ Save
```

---

## Option 2: Command Line Setup (dconf)

If you prefer terminal or need scripting:

### Simple One-Liner
```bash
# Replace YOUR_USERNAME with your actual username
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/']"

gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ name "Clipboard Manager"

gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ command "/home/YOUR_USERNAME/.local/bin/clipboard-select"

gsettings set org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ binding "Super_L+v"
```

### Step-by-Step Command Line

**1. Get your username:**
```bash
echo $USER
```

**2. Set up the custom keybinding:**
```bash
# First, create the keybinding entry
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings \
  "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/']"

# Set the name
gsettings set \
  org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
  name "Clipboard Manager"

# Set the command (replace sheri with your username)
gsettings set \
  org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
  command "/home/sheri/.local/bin/clipboard-select"

# Set the keyboard binding
gsettings set \
  org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
  binding "Super_L+v"
```

**3. Verify it worked:**
```bash
# Check all custom keybindings
gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings

# Should show:
# ['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/']
```

---

## Option 3: Script-Based Setup

Use this script to automate the setup:

```bash
#!/bin/bash
# setup-gnome-clipboard.sh

USERNAME=$(whoami)
USER_HOME="/home/$USERNAME"
SCRIPT_PATH="$USER_HOME/.local/bin/clipboard-select"

echo "Setting up GNOME Wayland clipboard manager..."
echo "Username: $USERNAME"
echo "Script path: $SCRIPT_PATH"

# Verify script exists
if [ ! -f "$SCRIPT_PATH" ]; then
    echo "ERROR: Script not found at $SCRIPT_PATH"
    exit 1
fi

# Set up custom keybinding
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings \
  "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/']"

gsettings set \
  org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
  name "Clipboard Manager"

gsettings set \
  org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
  command "$SCRIPT_PATH"

gsettings set \
  org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
  binding "Super_L+v"

echo "✓ Clipboard manager shortcut configured!"
echo "Test: Press Super+V"
```

Save as `setup-gnome-clipboard.sh`, then:
```bash
chmod +x setup-gnome-clipboard.sh
./setup-gnome-clipboard.sh
```

---

## Troubleshooting

### Issue: Shortcut Doesn't Appear in Settings

```bash
# Restart GNOME Shell
alt+F2
r
# Or press Enter
```

### Issue: Super+V Not Working

**1. Verify the binding was set:**
```bash
gsettings get org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ binding
# Should show: 'Super_L+v'
```

**2. Verify the command:**
```bash
gsettings get org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ command
# Should show: '/home/YOUR_USERNAME/.local/bin/clipboard-select'
```

**3. Check if script exists and is executable:**
```bash
ls -la ~/.local/bin/clipboard-select
# Should show: -rwxr-xr-x (with x for execute)

# If not executable:
chmod +x ~/.local/bin/clipboard-select
```

**4. Test the script manually:**
```bash
~/.local/bin/clipboard-select
# Should open the clipboard menu
```

**5. Restart GNOME Shell:**
```bash
# Press Alt+F2
# Type: r
# Press Enter
```

### Issue: "Super+V" conflicts with another shortcut

1. Go to Settings → Keyboard
2. Search for the conflicting shortcut
3. Change one of them (yours or the conflicting one)
4. Use `Super+Shift+V` or another combination instead

**To set alternative binding via command line:**
```bash
# Use Super+Shift+V instead
gsettings set \
  org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
  binding "Super_L+Shift_L+v"
```

### Issue: Permission denied when running script

```bash
# Make sure it's executable
chmod +x ~/.local/bin/clipboard-select

# And that xdotool/ydotool can access input
sudo usermod -a -G input $USER
# Then log out and back in
```

---

## GNOME-Specific Notes

### Keybinding Syntax

| Key | dconf Syntax |
|-----|--------------|
| Super | `Super_L` or `Super_R` |
| Shift | `Shift_L` or `Shift_R` |
| Control | `Control_L` or `Control_R` |
| Alt | `Alt_L` or `Alt_R` |
| Letter | `a`, `b`, `c`, etc. (lowercase) |

**Examples:**
- `Super_L+v` = Super+V
- `Super_L+Shift_L+v` = Super+Shift+V
- `Control_L+Alt_L+c` = Ctrl+Alt+C

### Reset to Defaults

To clear all custom keybindings:
```bash
gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings "[]"
```

### View All Custom Keybindings

```bash
gsettings get org.gnome.settings-daemon.plugins.media-keys custom-keybindings
```

### Using dconf-editor (GUI)

If you prefer a GUI for dconf:

```bash
# Install dconf-editor (if not already installed)
sudo pacman -S dconf-editor

# Open it
dconf-editor

# Navigate to:
# org → gnome → settings-daemon → plugins → media-keys → custom-keybindings
```

---

## GNOME Activities Integration

GNOME also has "Activities" search - you can directly search for and launch applications:

1. Press `Super` (Activities hotkey in GNOME)
2. Type "Clipboard" 
3. It will show your clipboard manager

**However**, using a dedicated hotkey (Super+V) is much faster than searching.

---

## Alternative: Use systemd User Service Timer

For advanced users who want even more control:

Create `~/.config/systemd/user/clipboard-hotkey.timer` to listen for hotkeys system-wide.

*(This is covered in the optional daemon script included in the clipboard manager package.)*

---

## Verification Checklist

- [ ] Verified you're on GNOME Wayland: `echo $XDG_SESSION_TYPE` (should show "wayland")
- [ ] Clipboard daemon is running: `systemctl --user status clipboard-monitor.service`
- [ ] Script is executable: `ls -la ~/.local/bin/clipboard-select` (has `x` flag)
- [ ] Hotkey is set in GNOME Settings (or dconf)
- [ ] Test: Press Super+V → menu appears
- [ ] Test: Copy something → select from menu → paste works

---

## Quick Reference

```bash
# Test the clipboard manager manually
~/.local/bin/clipboard-select

# Check if service is running
systemctl --user status clipboard-monitor.service

# View clipboard history
cliphist list | head -20

# Verify GNOME Wayland
echo $XDG_SESSION_TYPE  # Should be "wayland"

# Restart GNOME Shell (if hotkey not working)
alt+F2, type: r, press Enter

# Check dconf setting
gsettings get org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ binding
```

---

## GNOME-Specific Advantages

✅ **No config file needed** - All settings in GNOME Settings
✅ **Easy to manage** - Shared with other GNOME shortcuts
✅ **Works with multiple displays** - GNOME handles window management
✅ **Respects GNOME themes** - Menu adapts to light/dark mode
✅ **Proper focus handling** - GNOME manages window focus for us
✅ **Integrated with Activities** - Can search for clipboard manager


# KDE Plasma Wayland - Clipboard Manager Setup
# Configure global shortcuts in KDE Plasma with Wayland backend

# ============================================================================
# GUI METHOD (Recommended for KDE)
# ============================================================================
#
# 1. Open System Settings (Activities → Settings)
# 2. Navigate to: Shortcuts → Custom Shortcuts
# 3. Click: Create New
# 4. Configure:
#    - Description: Clipboard Manager
#    - Action: /home/$USER/.local/bin/clipboard-select
#    - Trigger: Press the key combo for Meta+V
# 5. Save
# 6. Log out and back in (or restart KDE)

# ============================================================================
# COMMAND LINE METHOD (for scripting/automation)
# ============================================================================
#
# KDE stores shortcuts in ~/.config/kglobalshortcutsrc
# Add this section to that file:

[clipboard-manager]
_k_friendly_name=Clipboard Manager
Activate=Meta+V

# Then run:
# kquitapp5 plasmashell && kstart5 plasmashell &
# (Restarts KDE to apply shortcuts)

# ============================================================================
# CONFIGURATION FILE METHOD
# ============================================================================
#
# Edit ~/.config/kglobalshortcutsrc directly:
#
# [org.kde.plasmashell][Global Shortcuts]
# activate clipboard manager=Meta+V

# ============================================================================
# KDE WAYLAND-SPECIFIC NOTES
# ============================================================================
#
# 1. WAYLAND BACKEND: Ensure you're using Wayland:
#    - In login screen, click power icon (bottom right)
#    - Select "Plasma on Wayland"
#    - Restart/logout
#
# 2. VIRTUAL KEYBOARD: KDE uses virtual input device for pasting
#    - No extra permissions needed
#    - Paste via Ctrl+V should work automatically
#
# 3. TESTING SHORTCUT:
#    - Go to System Settings → Shortcuts → All Applications
#    - Search for custom shortcuts
#    - Verify "Clipboard Manager" is listed
#
# 4. LOGGING: Debug KDE shortcuts with:
#    $ journalctl --user -xe | grep plasmashell
#
# 5. FALLBACK: If GUI custom shortcuts don't work, create a .desktop file:
#
#    Create ~/.local/share/applications/clipboard-manager.desktop:
#    
#    [Desktop Entry]
#    Type=Application
#    Name=Clipboard Manager
#    Exec=/home/$USER/.local/bin/clipboard-select
#    NoDisplay=true
#
#    Then use System Settings → Shortcuts and bind to application

# ============================================================================
# ALTERNATIVE: Use KDE's Built-in Clipboard Widget
# ============================================================================
#
# KDE has a built-in clipboard widget but it's limited
# Our solution provides better history and search
# But if you want to integrate with KDE:
#
# 1. Right-click panel
# 2. Add Widget
# 3. Search "clipboard"
# 4. Add "Clipboard"
#
# Then use Super+V to launch our enhanced menu anyway

# ============================================================================
# DEBUGGING SHORTCUTS IN KDE WAYLAND
# ============================================================================
#
# If Meta+V doesn't work:
#
# 1. Verify the config was saved:
#    grep -i "clipboard\|meta+v" ~/.config/kglobalshortcutsrc
#
# 2. Check if kglobalshortcutsrc is being read:
#    kreadconfig5 --file kglobalshortcutsrc --group "[Custom]" \
#                 --key "Activate"
#
# 3. Restart KDE's shortcut daemon:
#    kquitapp5 kglobalshortcuts && sleep 1 && kstart5 kglobalshortcuts &
#
# 4. Verify the executable exists and is executable:
#    ls -la ~/.local/bin/clipboard-select
#    chmod +x ~/.local/bin/clipboard-select
#
# 5. Test manually from terminal:
#    ~/.local/bin/clipboard-select
#
# 6. Check KDE logs:
#    journalctl --user-unit=plasmashell -n 50

# ============================================================================
# EXAMPLE: Complete kglobalshortcutsrc Entry
# ============================================================================
#
# At the end of ~/.config/kglobalshortcutsrc, add:
#
# [clipboard-manager]
# _k_friendly_name=Clipboard Manager
# _k_default_description=Open clipboard history
# Activate=Meta+V
#
# Then log out and back in

# ============================================================================

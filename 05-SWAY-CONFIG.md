# Sway Configuration - Clipboard Manager Binding
# Add these lines to your ~/.config/sway/config
#
# Reference: https://man.archlinux.org/man/sway.1

# ============================================================================
# CLIPBOARD MANAGER HOTKEY BINDING
# ============================================================================

# Basic binding: Super+V opens clipboard manager
bindsym $mod+v exec ~/.local/bin/clipboard-select

# With modifiers
bindsym $mod+Shift+v exec ~/.local/bin/clipboard-select

# ============================================================================
# SWAY-SPECIFIC NOTES
# ============================================================================
#
# 1. $mod VARIABLE: Most Sway configs define $mod = Mod1 (Alt) or Mod4 (Super)
#    Check your config to see which is used, or add at the top:
#    set $mod Mod4
#
# 2. RELOAD CONFIG: After editing, run:
#    $ swaymsg reload
#    Or press $mod+Shift+C (if configured)
#
# 3. KEY NAMES: Use literal key names like 'v', 'V', 'Return', 'Tab'
#    To see available names, check /usr/share/X11/xkb/keycodes/ or use:
#    $ wev  (Wayland event viewer)
#
# 4. EXECUTION: The 'exec' command runs the specified program
#    - 'exec' runs without terminal
#    - 'exec --no-startup-id' suppresses startup notification
#
# 5. FOCUS BEHAVIOR: By default, the launched app gets focus
#    If you want to keep focus on the current window:
#    bindsym $mod+v exec [--no-focus] ~/.local/bin/clipboard-select
#
# 6. DEBUGGING:
#    - View all bound keys: swaymsg -t get_inputs
#    - Check Sway logs: journalctl --user-unit=sway
#    - Interactive test: swaymsg 'exec ~/.local/bin/clipboard-select'
#
# 7. FLOATING WINDOW: To open the menu as floating:
#    bindsym $mod+v exec [floating] ~/.local/bin/clipboard-select
#
# ============================================================================
# EXAMPLE COMPLETE BINDS SECTION (for reference)
# ============================================================================
#
# set $mod Mod4
# 
# # Standard bindings
# bindsym $mod+Return exec alacritty
# bindsym $mod+q kill
# bindsym $mod+d exec wofi --show=drun
# 
# # Clipboard manager (add this)
# bindsym $mod+v exec ~/.local/bin/clipboard-select
#
# ============================================================================

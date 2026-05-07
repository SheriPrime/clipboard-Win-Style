# Hyprland Configuration - Clipboard Manager Binding
# Add these lines to your ~/.config/hypr/hyprland.conf
# 
# Reference: https://wiki.hyprland.org/Configuring/Binds/

# ============================================================================
# CLIPBOARD MANAGER HOTKEY BINDING
# ============================================================================

# Basic binding: Super+V opens clipboard manager
bind = SUPER, V, exec, ~/.local/bin/clipboard-select

# Alternative: Use Hyprland's built-in execution with notification
bind = SUPER, V, exec, notify-send "Opening Clipboard..." && ~/.local/bin/clipboard-select

# Alternative: If you want to use Shift+Super+V as well
bind = SUPER SHIFT, V, exec, ~/.local/bin/clipboard-select

# ============================================================================
# HYPRLAND-SPECIFIC NOTES
# ============================================================================
#
# 1. SUPER key: Use $mod variable if defined elsewhere, or SUPER directly
#    Most Hyprland configs use: $mod = SUPER
#    So you might also write: bind = $mod, V, exec, ~/.local/bin/clipboard-select
#
# 2. RELOAD CONFIG: After editing, run:
#    $ hyprctl reload
#
# 3. DISPATCHER: You can also use Hyprland's dispatcher mechanism:
#    bind = SUPER, V, exec, [float] ~/.local/bin/clipboard-select
#    (This would float the clipboard menu window)
#
# 4. EDITOR CHECK: To find the exact key name, use xev or similar:
#    $ wev  (Wayland event viewer - install from AUR if needed)
#
# 5. DEBUGGING BINDINGS:
#    - View all bound keys: hyprctl binds
#    - Monitor executed commands: hyprctl -m (interactive monitor)
#    - Check Hyprland logs: tail -f ~/.cache/hyprland/latest.log
#
# 6. TIMING ISSUE: If binding doesn't trigger immediately, add a small
#    delay to ensure clipboard daemon is ready:
#    bind = SUPER, V, exec, sleep 0.1 && ~/.local/bin/clipboard-select
#
# ============================================================================
# EXAMPLE COMPLETE BINDS SECTION (for reference)
# ============================================================================
#
# # Standard keybindings
# bind = $mod, E, exec, ~/.local/bin/clipboard-select
# bind = $mod, Return, exec, kitty
# bind = $mod, Q, killactive
# 
# # Clipboard manager (add this)
# bind = $mod, V, exec, ~/.local/bin/clipboard-select
#
# ============================================================================

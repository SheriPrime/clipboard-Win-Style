#!/bin/bash
# SMART-INSTALL.sh - Automatic setup for Wayland Clipboard Manager
# Auto-detects your desktop environment and configures everything
# Supports: Hyprland, Sway, KDE Wayland, GNOME Wayland, Cosmic, and generic Wayland

set -e

# ============================================================================
# COLORS & OUTPUT
# ============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_header() {
    echo -e "${BLUE}=== $1 ===${NC}"
}

log_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

log_error() {
    echo -e "${RED}✗ $1${NC}"
    exit 1
}

log_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

log_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

# ============================================================================
# DETECT ENVIRONMENT
# ============================================================================

detect_environment() {
    log_header "Detecting Desktop Environment"
    
    # Get desktop environment
    DESKTOP="${XDG_CURRENT_DESKTOP}"
    SESSION_TYPE="${XDG_SESSION_TYPE}"
    
    log_info "XDG_CURRENT_DESKTOP: $DESKTOP"
    log_info "XDG_SESSION_TYPE: $SESSION_TYPE"
    
    # Verify Wayland
    if [ "$SESSION_TYPE" != "wayland" ]; then
        log_warning "Not running Wayland (SESSION_TYPE=$SESSION_TYPE)"
        read -p "Continue anyway? (y/n) " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
    
    # Identify the desktop
    if [[ "$DESKTOP" == *"Hyprland"* ]]; then
        DETECTED_DE="hyprland"
        CONFIG_FILE="$HOME/.config/hypr/hyprland.conf"
    elif [[ "$DESKTOP" == *"sway"* ]]; then
        DETECTED_DE="sway"
        CONFIG_FILE="$HOME/.config/sway/config"
    elif [[ "$DESKTOP" == *"KDE"* ]] || [[ "$DESKTOP" == *"Plasma"* ]]; then
        DETECTED_DE="kde"
        CONFIG_FILE="$HOME/.config/kglobalshortcutsrc"
    elif [[ "$DESKTOP" == *"GNOME"* ]]; then
        DETECTED_DE="gnome"
        CONFIG_FILE="dconf"  # Not a file, uses gsettings
    elif [[ "$DESKTOP" == *"COSMIC"* ]]; then
        DETECTED_DE="cosmic"
        CONFIG_FILE="$HOME/.config/cosmic/keybindings.ron"
    else
        log_warning "Unknown desktop environment: $DESKTOP"
        log_info "Will use generic Wayland setup"
        DETECTED_DE="wayland"
        CONFIG_FILE="none"
    fi
    
    log_success "Detected: ${DETECTED_DE^^}"
    echo ""
}

# ============================================================================
# INSTALL PACKAGES
# ============================================================================

install_packages() {
    log_header "Installing Required Packages"
    
    echo "Running: sudo pacman -S --needed wl-clipboard cliphist wofi xdotool ydotool xclip"
    sudo pacman -S --needed --noconfirm \
        wl-clipboard \
        cliphist \
        wofi \
        xdotool \
        ydotool \
        xclip
    
    log_success "Packages installed"
    echo ""
}

# ============================================================================
# CREATE DIRECTORIES
# ============================================================================

create_directories() {
    log_header "Creating Directories"
    
    mkdir -p ~/.local/bin
    mkdir -p ~/.local/share/cliphist
    mkdir -p ~/.config/systemd/user
    
    log_success "Directories created"
    echo ""
}

# ============================================================================
# COPY SCRIPTS
# ============================================================================

copy_scripts() {
    log_header "Copying Scripts"
    
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    
    # Copy daemon
    if [ -f "$SCRIPT_DIR/clipboard-daemon-optimized.sh" ]; then
        cp "$SCRIPT_DIR/clipboard-daemon-optimized.sh" ~/.local/bin/clipboard-daemon
    elif [ -f "$SCRIPT_DIR/02-clipboard-daemon.sh" ]; then
        cp "$SCRIPT_DIR/02-clipboard-daemon.sh" ~/.local/bin/clipboard-daemon
    else
        log_error "clipboard-daemon.sh not found in $SCRIPT_DIR"
    fi
    chmod +x ~/.local/bin/clipboard-daemon
    log_success "Copied clipboard-daemon"
    
    # Copy selector
    if [ -f "$SCRIPT_DIR/clipboard-select-optimized.sh" ]; then
        cp "$SCRIPT_DIR/clipboard-select-optimized.sh" ~/.local/bin/clipboard-select
    elif [ -f "$SCRIPT_DIR/03-clipboard-select.sh" ]; then
        cp "$SCRIPT_DIR/03-clipboard-select.sh" ~/.local/bin/clipboard-select
    else
        log_error "clipboard-select.sh not found in $SCRIPT_DIR"
    fi
    chmod +x ~/.local/bin/clipboard-select
    log_success "Copied clipboard-select"
    
    # Copy service file
    if [ -f "$SCRIPT_DIR/04-clipboard-monitor.service" ]; then
        mkdir -p ~/.config/systemd/user
        cp "$SCRIPT_DIR/04-clipboard-monitor.service" ~/.config/systemd/user/
    else
        log_error "04-clipboard-monitor.service not found in $SCRIPT_DIR"
    fi
    log_success "Copied systemd service"
    echo ""
}

# ============================================================================
# PERMISSIONS SETUP
# ============================================================================

setup_permissions() {
    log_header "Setting Up Permissions"
    
    if ! groups "$USER" | grep -q input; then
        echo "Adding $USER to input group (ydotool needs this)..."
        sudo usermod -a -G input "$USER"
        log_warning "You must log out and log back in for group changes to take effect"
        NEEDS_LOGOUT=1
    else
        log_success "Already in input group"
    fi
    echo ""
}

# ============================================================================
# CONFIGURE HOTKEY BINDING
# ============================================================================

configure_hyprland() {
    log_info "Configuring Hyprland hotkey..."
    
    if [ ! -f "$CONFIG_FILE" ]; then
        log_warning "Config file not found: $CONFIG_FILE"
        log_info "Please manually add this line to your hyprland.conf:"
        echo "    bind = SUPER, V, exec, ~/.local/bin/clipboard-select"
        return
    fi
    
    # Backup config
    cp "$CONFIG_FILE" "$CONFIG_FILE.backup.$(date +%s)"
    
    # Check if already exists
    if grep -q "clipboard-select" "$CONFIG_FILE"; then
        log_info "Hotkey already configured in hyprland.conf"
        return
    fi
    
    # Add binding
    echo "" >> "$CONFIG_FILE"
    echo "# Clipboard Manager (added by smart-install)" >> "$CONFIG_FILE"
    echo "bind = SUPER, V, exec, ~/.local/bin/clipboard-select" >> "$CONFIG_FILE"
    
    log_success "Added hotkey binding to hyprland.conf"
    log_info "Reloading Hyprland..."
    hyprctl reload 2>/dev/null || log_warning "Could not reload Hyprland (might reload on next focus)"
}

configure_sway() {
    log_info "Configuring Sway hotkey..."
    
    if [ ! -f "$CONFIG_FILE" ]; then
        log_warning "Config file not found: $CONFIG_FILE"
        log_info "Please manually add this line to your sway config:"
        echo "    bindsym \$mod+v exec ~/.local/bin/clipboard-select"
        return
    fi
    
    # Backup config
    cp "$CONFIG_FILE" "$CONFIG_FILE.backup.$(date +%s)"
    
    # Check if already exists
    if grep -q "clipboard-select" "$CONFIG_FILE"; then
        log_info "Hotkey already configured in sway config"
        return
    fi
    
    # Add binding
    echo "" >> "$CONFIG_FILE"
    echo "# Clipboard Manager (added by smart-install)" >> "$CONFIG_FILE"
    echo "bindsym \$mod+v exec ~/.local/bin/clipboard-select" >> "$CONFIG_FILE"
    
    log_success "Added hotkey binding to sway config"
    log_info "Reloading Sway..."
    swaymsg reload 2>/dev/null || log_warning "Could not reload Sway"
}

configure_kde() {
    log_info "Configuring KDE hotkey..."
    
    # Use kwriteconfig to write to kglobalshortcutsrc
    if ! command -v kwriteconfig5 &>/dev/null; then
        log_warning "kwriteconfig5 not found, using manual config method"
        
        # Manual config
        if [ -f "$CONFIG_FILE" ]; then
            cp "$CONFIG_FILE" "$CONFIG_FILE.backup.$(date +%s)"
        fi
        
        # Create section if it doesn't exist
        if ! grep -q "\[clipboard-manager\]" "$CONFIG_FILE" 2>/dev/null; then
            echo "" >> "$CONFIG_FILE"
            echo "[clipboard-manager]" >> "$CONFIG_FILE"
            echo "Activate=Meta+V" >> "$CONFIG_FILE"
            log_success "Added hotkey to kglobalshortcutsrc"
        fi
        
        return
    fi
    
    # Use kwriteconfig
    kwriteconfig5 --file kglobalshortcutsrc --group "clipboard-manager" --key "Activate" "Meta+V"
    log_success "Configured KDE shortcut"
    log_info "Shortcuts will be active after restarting KDE Plasma"
}

configure_gnome() {
    log_info "Configuring GNOME hotkey..."
    
    # Use gsettings to configure
    gsettings set org.gnome.settings-daemon.plugins.media-keys custom-keybindings \
        "['/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/']" 2>/dev/null
    
    gsettings set \
        org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
        name "Clipboard Manager" 2>/dev/null
    
    gsettings set \
        org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
        command "/home/$USER/.local/bin/clipboard-select" 2>/dev/null
    
    gsettings set \
        org.gnome.settings-daemon.plugins.media-keys.custom-keybinding:/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/clipboard-manager/ \
        binding "Super_L+v" 2>/dev/null
    
    log_success "Configured GNOME shortcut via gsettings"
}

configure_cosmic() {
    log_warning "Cosmic (DE) detected - manual keybinding configuration required"
    log_info "Please configure Meta+V in Cosmic Settings → Keyboard Shortcuts → Custom"
    log_info "Command: ~/.local/bin/clipboard-select"
}

configure_hotkey() {
    log_header "Configuring Hotkey Binding"
    
    case "$DETECTED_DE" in
        hyprland)
            configure_hyprland
            ;;
        sway)
            configure_sway
            ;;
        kde)
            configure_kde
            ;;
        gnome)
            configure_gnome
            ;;
        cosmic)
            configure_cosmic
            ;;
        wayland)
            log_warning "Generic Wayland detected - please manually configure Super+V hotkey"
            log_info "For your compositor, add this command to the key binding:"
            log_info "    ~/.local/bin/clipboard-select"
            ;;
    esac
    
    echo ""
}

# ============================================================================
# ENABLE SYSTEMD SERVICE
# ============================================================================

enable_service() {
    log_header "Enabling Systemd Service"
    
    systemctl --user daemon-reload
    systemctl --user enable clipboard-monitor.service
    systemctl --user start clipboard-monitor.service
    
    log_success "Service enabled and started"
    
    # Verify
    sleep 1
    if systemctl --user is-active --quiet clipboard-monitor.service; then
        log_success "Service is running"
    else
        log_error "Service failed to start. Check logs with: journalctl --user-unit=clipboard-monitor.service"
    fi
    
    echo ""
}

# ============================================================================
# TESTING
# ============================================================================

test_setup() {
    log_header "Testing Setup"
    
    # Test 1: Check if scripts exist and are executable
    if [ -x ~/.local/bin/clipboard-daemon ]; then
        log_success "clipboard-daemon is executable"
    else
        log_error "clipboard-daemon not executable"
    fi
    
    if [ -x ~/.local/bin/clipboard-select ]; then
        log_success "clipboard-select is executable"
    else
        log_error "clipboard-select not executable"
    fi
    
    # Test 2: Test clipboard
    log_info "Testing clipboard functionality..."
    if echo "test" | wl-copy && [ "$(wl-paste)" = "test" ]; then
        log_success "Clipboard (wl-copy/wl-paste) working"
    else
        log_warning "Clipboard test failed - verify wl-clipboard is working"
    fi
    
    # Test 3: Test cliphist
    if command -v cliphist &>/dev/null; then
        log_success "cliphist is installed"
    else
        log_error "cliphist not found"
    fi
    
    # Test 4: Check service
    if systemctl --user is-active --quiet clipboard-monitor.service; then
        log_success "Clipboard monitor service is running"
    else
        log_error "Clipboard monitor service not running"
    fi
    
    echo ""
}

# ============================================================================
# SUMMARY
# ============================================================================

print_summary() {
    log_header "Installation Complete!"
    
    echo ""
    echo "Your system has been configured for ${DETECTED_DE^^}:"
    echo ""
    echo "  Desktop Environment: ${DETECTED_DE^^}"
    echo "  Hotkey: Super+V"
    echo "  Service: clipboard-monitor.service (running)"
    echo ""
    
    echo "Next steps:"
    echo "  1. Test: Press Super+V to open the clipboard menu"
    echo "  2. Copy something: echo 'test' | wl-copy"
    echo "  3. Select from menu and paste"
    echo ""
    
    if [ "$NEEDS_LOGOUT" = "1" ]; then
        echo -e "${YELLOW}⚠ IMPORTANT: Log out and log back in for group changes to take effect${NC}"
        echo ""
    fi
    
    echo "For help:"
    echo "  - View all history:     cliphist list"
    echo "  - Check service status: systemctl --user status clipboard-monitor.service"
    echo "  - View service logs:    journalctl --user-unit=clipboard-monitor.service -f"
    echo "  - Read docs:            See 09-COMPLETE-SETUP-GUIDE.md"
    echo ""
    log_success "Setup Complete!"
}

# ============================================================================
# MAIN FLOW
# ============================================================================

main() {
    echo ""
    log_header "Wayland Clipboard Manager - Smart Installer"
    echo ""
    
    detect_environment
    install_packages
    create_directories
    copy_scripts
    setup_permissions
    configure_hotkey
    enable_service
    test_setup
    print_summary
}

# Run main
main "$@"

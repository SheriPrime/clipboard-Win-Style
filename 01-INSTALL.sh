#!/bin/bash
# 01-INSTALL.sh - Automated setup for Wayland Clipboard Manager
# Installs dependencies, creates directories, enables services

set -e

echo "=== Wayland Clipboard Manager - Installation Script ==="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 1. Install system packages
echo -e "${YELLOW}[1/4] Installing Arch packages...${NC}"
sudo pacman -S --needed --noconfirm wl-clipboard cliphist wofi ydotool xclip

echo -e "${GREEN}✓ Packages installed${NC}"
echo ""

# 2. Create necessary directories
echo -e "${YELLOW}[2/4] Creating directories...${NC}"
mkdir -p ~/.config/systemd/user
mkdir -p ~/.local/share/cliphist
mkdir -p ~/.local/bin
mkdir -p ~/.config/wofi
mkdir -p ~/.local/share/clipboard-scripts

echo -e "${GREEN}✓ Directories created${NC}"
echo ""

# 3. Grant ydotool permissions (optional but recommended)
echo -e "${YELLOW}[3/4] Setting up ydotool permissions...${NC}"
if ! groups $USER | grep -q input; then
    echo "Adding $USER to 'input' group (requires sudo)..."
    sudo usermod -a -G input $USER
    echo -e "${YELLOW}⚠ Please log out and log back in for group changes to take effect${NC}"
else
    echo -e "${GREEN}✓ Already in input group${NC}"
fi
echo ""

# 4. Enable systemd user service
echo -e "${YELLOW}[4/4] Setting up systemd services...${NC}"
systemctl --user daemon-reload
if systemctl --user is-enabled clipboard-monitor.service &>/dev/null 2>&1; then
    echo "Service already enabled"
else
    systemctl --user enable clipboard-monitor.service || echo "Note: Enable manually after services are created"
fi

echo ""
echo -e "${GREEN}=== Installation Complete ===${NC}"
echo ""
echo "Next steps:"
echo "1. Create the script files in ~/.local/bin/ and ~/.local/share/clipboard-scripts/"
echo "2. Create systemd service files in ~/.config/systemd/user/"
echo "3. Add keybinding to your compositor config (Hyprland/Sway/KDE)"
echo "4. Start the service: systemctl --user start clipboard-monitor.service"
echo "5. Test with Super+V"
echo ""
echo "See 00-IMPLEMENTATION-PLAN.md for detailed instructions."

#!/bin/bash

# Permanent RTL8852AU Driver Installation Script
# Installs module to /lib/modules and configures auto-load

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}RTL8852AU Permanent Installer${NC}"
echo -e "${BLUE}================================${NC}\n"

# Check if running as root indirectly (via sudo)
if [ "$EUID" -ne 0 ]; then 
    echo -e "${YELLOW}This script requires sudo privileges.${NC}"
    echo "Please run: sudo bash install-permanent.sh"
    exit 1
fi

DRIVER_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE_NAME="8852au.ko"
MODULE_PATH="$DRIVER_PATH/$MODULE_NAME"
KERNEL_VERSION=$(uname -r)
INSTALL_DIR="/lib/modules/$KERNEL_VERSION/kernel/drivers/net/wireless/realtek/rtl8852au"

# Step 1: Verify module exists
echo -e "${BLUE}[1/4]${NC} Verifying module..."
if [ ! -f "$MODULE_PATH" ]; then
    echo -e "${RED}✗ Module not found at: $MODULE_PATH${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Module verified${NC}"

# Step 2: Create installation directory
echo -e "\n${BLUE}[2/4]${NC} Creating installation directory..."
mkdir -p "$INSTALL_DIR"
echo -e "${GREEN}✓ Directory created: $INSTALL_DIR${NC}"

# Step 3: Copy module
echo -e "\n${BLUE}[3/4]${NC} Installing module..."
cp "$MODULE_PATH" "$INSTALL_DIR/"
echo -e "${GREEN}✓ Module installed${NC}"

# Step 4: Update module dependencies and configure auto-load
echo -e "\n${BLUE}[4/4]${NC} Configuring auto-load..."
depmod -a
echo "cfg80211" > /etc/modules-load.d/8852au.conf
echo "8852au" >> /etc/modules-load.d/8852au.conf

if [ -f /etc/modprobe.d/8852au.conf ]; then
    echo -e "${YELLOW}⚠ Modprobe config already exists${NC}"
else
    # Optional: Create modprobe config for parameters
    cat > /etc/modprobe.d/8852au.conf << 'EOF'
# RTL8852AU Driver Configuration
# Options can be added here to customize driver behavior

# Example: Disable power saving (may improve stability)
# options 8852au rtw_power_mgnt=0

# Example: Enable debug logging
# options 8852au rtw_drv_log_level=4
EOF
    echo -e "${GREEN}✓ Modprobe config created${NC}"
fi

echo -e "\n${BLUE}================================${NC}"
echo -e "${GREEN} Installation Complete!${NC}"
echo -e "${BLUE}================================${NC}"
echo ""
echo "The driver will now:"
echo "  ✓ Auto-load when system boots"
echo "  ✓ Load cfg80211 dependency automatically"
echo ""
echo "Your WiFi interface should be available after reboot."
echo ""
echo "To test immediately without rebooting:"
echo "  sudo modprobe cfg80211"
echo "  sudo modprobe 8852au"
echo ""
echo "Or unload the current temporary module and reload from permanent location:"
echo "  sudo rmmod 8852au"
echo "  sudo modprobe 8852au"
echo ""

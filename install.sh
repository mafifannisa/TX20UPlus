#!/bin/bash

# RTL8852AU Driver Installation Script
# Kernel 6.17.0-14-generic Compatible

set -e  # Exit on error

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}================================${NC}"
echo -e "${BLUE}RTL8852AU Driver Installer${NC}"
echo -e "${BLUE}================================${NC}\n"

# Check if running as root indirectly (via sudo)
if [ "$EUID" -ne 0 ]; then 
    echo -e "${YELLOW}This script requires sudo privileges.${NC}"
    echo "Please run: sudo bash install.sh"
    exit 1
fi

DRIVER_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODULE_NAME="8852au.ko"
MODULE_PATH="$DRIVER_PATH/$MODULE_NAME"

# Step 1: Check if module exists
echo -e "${BLUE}[1/5]${NC} Checking for kernel module..."
if [ ! -f "$MODULE_PATH" ]; then
    echo -e "${RED}✗ Module not found at: $MODULE_PATH${NC}"
    echo "Please compile the driver first: cd $DRIVER_PATH && make -j\$(nproc)"
    exit 1
fi
echo -e "${GREEN}✓ Module found: $MODULE_NAME${NC}"

# Step 2: Check kernel version
echo -e "\n${BLUE}[2/5]${NC} Checking kernel compatibility..."
KERNEL_VERSION=$(uname -r)
echo -e "${GREEN}✓ Current kernel: $KERNEL_VERSION${NC}"

# Step 3: Load cfg80211 dependency
echo -e "\n${BLUE}[3/5]${NC} Loading cfg80211 dependency..."
if modprobe cfg80211 2>/dev/null; then
    echo -e "${GREEN}✓ cfg80211 module loaded${NC}"
else
    echo -e "${YELLOW}⚠ Could not load cfg80211 automatically${NC}"
    echo "Continuing anyway..."
fi

# Step 4: Load 8852au driver
echo -e "\n${BLUE}[4/5]${NC} Loading 8852au driver..."
if insmod "$MODULE_PATH"; then
    echo -e "${GREEN}✓ Driver loaded successfully${NC}"
else
    echo -e "${RED}✗ Failed to load driver${NC}"
    echo "Checking kernel logs for errors:"
    dmesg | tail -5
    exit 1
fi

# Step 5: Verify installation
echo -e "\n${BLUE}[5/5]${NC} Verifying installation..."
if lsmod | grep -q "8852au"; then
    echo -e "${GREEN}✓ Module is loaded${NC}"
    
    # Check for WiFi interface
    WIFI_INTERFACE=$(ip link | grep -o 'wlx[a-f0-9]*' | head -1)
    if [ -n "$WIFI_INTERFACE" ]; then
        echo -e "${GREEN}✓ WiFi interface detected: $WIFI_INTERFACE${NC}"
        echo ""
        echo -e "${BLUE}================================${NC}"
        echo -e "${GREEN} Installation Successful!${NC}"
        echo -e "${BLUE}================================${NC}"
        echo ""
        echo "WiFi Interface: $WIFI_INTERFACE"
        echo ""
        echo "Next steps:"
        echo "1. Connect to WiFi using NetworkManager or CLI:"
        echo "   nmcli device wifi connect <SSID> password <PASSWORD>"
        echo ""
        echo "2. Or use iwconfig:"
        echo "   sudo iwconfig $WIFI_INTERFACE essid '<SSID>'"
        echo ""
        echo "To make this permanent across reboots, run:"
        echo "   sudo bash /path/to/tplink/install-permanent.sh"
    else
        echo -e "${YELLOW}⚠ Module loaded but WiFi interface not detected${NC}"
        echo "This may be OK if:"
        echo "  - No RTL8852AU adapter is connected"
        echo "  - The adapter needs time to initialize"
        echo ""
        echo "Check dmesg for more information:"
        echo "  dmesg | grep -i 8852au"
    fi
else
    echo -e "${RED}✗ Module failed to load${NC}"
    exit 1
fi

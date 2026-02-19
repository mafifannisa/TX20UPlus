# RTL8852AU Driver - Quick Reference Card

## 🚀 Installation (Choose One)

### Automatic Installation (Recommended)
```bash
cd ~/Downloads/tplink
sudo bash install.sh              # Test first
sudo bash install-permanent.sh    # Make permanent
```

### Manual Installation
```bash
sudo modprobe cfg80211           # Load dependency
sudo insmod ~/Downloads/tplink/8852au.ko
```

---

## ✅ Verification

### Check Module Status
```bash
lsmod | grep 8852au
```

### Check WiFi Interface
```bash
ip link | grep wlx
nmcli device | grep wifi
```

### Check Connection
```bash
nmcli device wifi list
```

---

## 🔗 WiFi Connection

### With NetworkManager GUI
- Click Network icon → Select WiFi network → Enter password

### With Command Line
```bash
# Connect to network
sudo nmcli device wifi connect "SSID" password "PASSWORD"

# Forget network
sudo nmcli connection delete "SSID"

# Disconnect
sudo nmcli device wifi disconnect
```

### Check IP Address
```bash
ip addr show wlxccbabd976a07
```

---

## 🔧 Troubleshooting

### Module Won't Load
```bash
# Load dependency first
sudo modprobe cfg80211

# Check errors
sudo dmesg | tail -20
```

### WiFi Interface Not Appearing
```bash
# Restart driver
sudo rmmod 8852au
sudo modprobe 8852au

# Or reload from fresh
sudo modprobe -r 8852au cfg80211
sudo modprobe cfg80211
sudo modprobe 8852au
```

### Slow Connection
```bash
# Check signal strength
nmcli device wifi | grep SSID

# Check network speed
iperf3 -c 192.168.1.1
```

---

## ❌ Uninstall

### Remove Temporary Load
```bash
sudo rmmod 8852au
```

### Remove Permanent Installation
```bash
sudo bash <<'EOF'
rm /lib/modules/$(uname -r)/kernel/drivers/net/wireless/realtek/rtl8852au/8852au.ko 2>/dev/null
rm /etc/modules-load.d/8852au.conf
rm /etc/modprobe.d/8852au.conf
depmod -a
EOF
```

---

## 📋 Common Network Commands

```bash
# Scan networks
sudo iwlist wlan0 scan 2>/dev/null | grep "ESSID\|Signal"

# Get DHCP IP
sudo dhclient wlxccbabd976a07

# Set static IP
sudo ip addr add 192.168.1.100/24 dev wlxccbabd976a07
sudo ip route add default via 192.168.1.1

# Test connection
ping 8.8.8.8

# Check DNS
cat /etc/resolv.conf
```

---

## 📁 Important Files

| File | Purpose | Size |
|------|---------|------|
| `8852au.ko` | Kernel module | 9.2 MB |
| `install.sh` | Quick test installer | 3.3 KB |
| `install-permanent.sh` | Auto-boot installer | 2.8 KB |
| `README_INSTALLATION.md` | Full documentation | 8.5 KB |
| `BUILD_SUMMARY.md` | Build information | 8.0 KB |

---

## 🔑 Key Points to Remember

✅ **Always load cfg80211 first** - it's required by the driver  
✅ **Test with install.sh before permanent installation**  
✅ **Recompile after kernel updates**  
✅ **Check dmesg if something fails**  

---

## 📞 Getting Help

### Check Kernel Logs
```bash
sudo dmesg | grep -i "8852au\|cfg80211\|rtl" | tail -20
```

### Check Module Information
```bash
modinfo 8852au.ko
modinfo /lib/modules/$(uname -r)/kernel/drivers/net/wireless/realtek/rtl8852au/8852au.ko
```

### Check System Info
```bash
uname -r                    # Kernel version
gcc --version              # Compiler version
cat /etc/os-release        # Linux distribution
```

---

## 🔗 Useful Resources

- **Linux Kernel Documentation**: https://www.kernel.org/doc/
- **Wireless Documentation**: https://wireless.wiki.kernel.org/
- **NetworkManager Manual**: https://networkmanager.dev/
- **Ubuntu Manpages**: https://manpages.ubuntu.com/

---

**Last Updated**: February 19, 2026  
**Driver Status**: ✅ Tested and Working  
**Kernel**: 6.17.0-14-generic

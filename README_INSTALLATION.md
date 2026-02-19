# RTL8852AU WiFi Driver Installation Guide

Panduan instalasi driver WiFi TP-Link RTL8852AU untuk Linux kernel 6.17.0-14-generic dan variannya.

## Daftar Isi
- [Instalasi Cepat (Quick Start)](#instalasi-cepat-quick-start)
- [Persyaratan Sistem](#persyaratan-sistem)
- [Persiapan](#persiapan)
- [Kompilasi Driver](#kompilasi-driver)
- [Instalasi Module](#instalasi-module)
- [Verifikasi Instalasi](#verifikasi-instalasi)
- [Troubleshooting](#troubleshooting)
- [Penghapusan Driver](#penghapusan-driver)

---

## Instalasi Cepat (Quick Start)

Untuk instalasi yang paling mudah, gunakan automated installation script:

### Opsi 1: Instalasi Manual (Test)

```bash
# Download/compile driver terlebih dahulu
cd ~/Downloads/tplink
make -j$(nproc)

# Jalankan script instalasi
sudo bash install.sh
```

### Opsi 2: Instalasi Permanen (Auto-boot)

```bash
cd ~/Downloads/tplink

# Pertama kali: compile dan test
make -j$(nproc)
sudo bash install.sh

# Jika test berhasil, install secara permanen
sudo bash install-permanent.sh

# Sistem akan auto-load driver saat boot
sudo reboot
```

---

## Persyaratan Sistem

### Versi Kernel yang Didukung
- Linux kernel **6.17.0-14-generic** (Ubuntu 24.04 LTS atau lebih baru)
- Kernel 6.x lainnya dengan konfigurasi yang kompatibel

### Dependensi yang Diperlukan

Pastikan software development tools terpasang:

```bash
sudo apt update
sudo apt install -y build-essential linux-headers-$(uname -r) git
```

### Hardware yang Didukung

Chip TP-Link dengan RTL8852AU, termasuk:
- Adapter USB TP-Link dengan ID vendor: `056E`, `2357`, `35BC`, `2001`
- Laptop dengan M.2 WiFi card RTL8852AU

---

## Persiapan

### 1. Clone atau Ekstrak Source Code

Jika belum memiliki source code:

```bash
cd ~/Downloads
# Extract dari file yang sudah ada
tar -xzf tplink_8852au.tar.gz
cd tplink
```

### 2. Verifikasi Struktur Direktori

Pastikan structure folder seperti ini:

```
tplink/
├── Makefile
├── core/
├── include/
├── os_dep/
├── phl/
├── platform/
├── README.md
└── README_INSTALLATION.md
```

---

## Kompilasi Driver

### 1. Bersihkan Build Sebelumnya (Opsional)

Jika pernah dikompilasi sebelumnya:

```bash
cd ~/Downloads/tplink
make clean
```

### 2. Kompilasi Driver

Kompilasi dengan menggunakan CPU cores yang tersedia:

```bash
cd ~/Downloads/tplink
make -j$(nproc)
```

**Output yang Diharapkan:**
```
  LD [M]  8852au.o
  MODPOST Module.symvers
  CC [M]  8852au.mod.o
  LD [M]  8852au.ko
```

**File Output:**
- `8852au.ko` - Kernel module (ukuran ~9.2 MB)

### 3. Verifikasi Hasil Kompilasi

```bash
ls -lh 8852au.ko
file 8852au.ko
modinfo 8852au.ko
```

Harus menunjukkan:
- ELF 64-bit LSB relocatable module
- Vermagic sesuai kernel yang sedang berjalan

---

## Instalasi Module

### 1. Instalasi Kernel Module

> **⚠️ PENTING**: Driver ini bergantung pada kernel module `cfg80211`. Pastikan dimuat terlebih dahulu!

**Metode 1: Instalasi Manual**

```bash
# Step 1: Load dependency terlebih dahulu
sudo modprobe cfg80211

# Step 2: Load 8852au driver
cd ~/Downloads/tplink
sudo insmod 8852au.ko

# Step 3: Verifikasi
lsmod | grep 8852au
```

Jika error "Unknown symbol", pastikan cfg80211 sudah dimuat dengan:
```bash
lsmod | grep cfg80211
```

**Metode 2: Copy ke Direktori Module (Permanen)**

```bash
cd ~/Downloads/tplink
sudo mkdir -p /lib/modules/$(uname -r)/kernel/drivers/net/wireless/realtek/rtl8852au
sudo cp 8852au.ko /lib/modules/$(uname -r)/kernel/drivers/net/wireless/realtek/rtl8852au/
sudo depmod -a
sudo modprobe 8852au
```

### 2. Load Module Otomatis saat Boot

Untuk memastikan driver dan dependensinya dimuat otomatis saat boot:

```bash
# Buat file untuk auto-load cfg80211 dan 8852au
sudo bash -c 'cat > /etc/modules-load.d/8852au.conf << EOF
# Load cfg80211 first (dependency)
cfg80211
# Then load 8852au driver
8852au
EOF'
```

Verifikasi:

```bash
cat /etc/modules-load.d/8852au.conf
```

Output yang diharapkan:
```
# Load cfg80211 first (dependency)
cfg80211
# Then load 8852au driver
8852au
```

---

## Verifikasi Instalasi

### 1. Cek Module Ter-load

```bash
lsmod | grep 8852au
```

Output yang diharapkan:
```
8852au               9461760  0
```

### 2. Cek Perangkat WiFi

```bash
iwconfig
```

atau

```bash
ip link show | grep wlan
```

Harus menampilkan interface WiFi (contoh: `wlan0`)

### 3. Cek Log Kernel

```bash
dmesg | tail -20
```

Cari line yang berisi `8852au` atau `RTL8852AU`

### 4. Scan WiFi Network

```bash
sudo iwlist wlan0 scan | head -30
```

atau dengan NetworkManager:

```bash
nmcli device wifi list
```

### 5. Cek Informasi Module Detail

```bash
modinfo /path/to/8852au.ko
```

Verifikasi bahwa:
- `vermagic` sesuai dengan `uname -r`
- `depends` hanya `cfg80211` (kernel module standard)

---

## Troubleshooting

### Problem 1: "Unknown symbol cfg80211_..." error saat insmod

**Penyebab**: Kernel module `cfg80211` belum dimuat.

**Solusi:**

```bash
# Load cfg80211 terlebih dahulu
sudo modprobe cfg80211

# Verifikasi cfg80211 berhasil dimuat
lsmod | grep cfg80211

# Output yang diharapkan:
# cfg80211             1462272  0

# Sekarang coba load driver 8852au
sudo insmod /path/to/8852au.ko

# Verifikasi hasilnya
lsmod | grep 8852au
```

**Jika tetap error**, coba recompile driver:

```bash
cd ~/Downloads/tplink
make clean
make -j$(nproc)
sudo modprobe cfg80211
sudo insmod 8852au.ko
```

### Problem 2: "No such file or directory" saat insmod

**Solusi:**

```bash
# Arahkan path penuh ke module
sudo insmod ~/Downloads/tplink/8852au.ko

# Atau copy ke lokasi standard
sudo cp ~/Downloads/tplink/8852au.ko /tmp/
sudo insmod /tmp/8852au.ko
```

### Problem 3: "Module compiled with different kernel version"

**Solusi:**

Recompile driver:

```bash
cd ~/Downloads/tplink
make clean
make -j$(nproc)
sudo modprobe cfg80211
sudo insmod 8852au.ko
```

### Problem 4: Kernel headers tidak cocok

**Solusi:**

```bash
# Update kernel headers
sudo apt update
sudo apt install --reinstall linux-headers-$(uname -r)

# Recompile
cd ~/Downloads/tplink
make clean
make -j$(nproc)
```

### Problem 5: WiFi tidak terdeteksi setelah loading

**Solusi:**

```bash
# Unload dan reload module
sudo rmmod 8852au
sudo sleep 2
sudo insmod ~/Downloads/tplink/8852au.ko

# Restart network manager
sudo systemctl restart NetworkManager

# atau untuk Ubuntu desktop
sudo systemctl restart networking
```

### Problem 6: Koneksi WiFi lambat atau sering putus

**Solusi:**

Update driver ke versi terbaru atau coba parameter:

```bash
# Unload dengan parameter
sudo rmmod 8852au

# Load dengan parameter power saving disabled
sudo insmod ~/Downloads/tplink/8852au.ko

# Cek log untuk informasi lebih lanjut
sudo dmesg | grep -i rtw
```

---

## Penghapusan Driver

### Hapus Module yang Dimuat

```bash
# Unload dari memory
sudo rmmod 8852au
```

### Hapus dari Direktori Sistem

Jika menggunakan instalasi permanen:

```bash
sudo rm /lib/modules/$(uname -r)/kernel/drivers/net/wireless/realtek/rtl8852au/8852au.ko
sudo depmod -a
```

### Hapus Konfigurasi Auto-load

```bash
sudo rm /etc/modules-load.d/8852au.conf
```

### Verifikasi Penghapusan

```bash
lsmod | grep 8852au  # Harus kosong/tidak ada output
```

---

## Tips & Trik

### 1. Update Driver Terbaru

Periksakan GitHub repository resmi atau TP-Link untuk update:

```bash
cd ~/Downloads/tplink
git pull origin main  # Jika dari Git repository
```

Kemudian recompile dan reinstall.

### 2. Opsi Konfigurasi Kompilasi

Edit `Makefile` untuk mengubah konfigurasi:

```makefile
# Contoh: Disable debugging
CONFIG_RTW_DEBUG = n

# Contoh: Enable power saving
CONFIG_POWER_SAVING = y
```

Kemudian recompile:

```bash
make clean
make -j$(nproc)
```

### 3. Monitor Performa WiFi

```bash
# Install tool monitoring
sudo apt install wireless-tools

# Monitor signal strength
watch -n 1 'iwconfig wlan0 | grep -i "signal\|rate"'
```

### 4. Backup Driver yang Working

```bash
cp ~/Downloads/tplink/8852au.ko ~/backup_8852au.ko.bak
```

---

## Informasi Support

### Versi Driver
- **RTL8852AU Driver Version**: v1.15.0.1-0-g487ee886 (release 2021-07-14)
- **Chip**: RTL8852AU
- **Interface**: USB / PCIE

### Chip yang Didukung
- RTL8852A (Primary)
- RTL8852B (experimental)
- RTL8852C (experimental)

### Kontak Vendor
- **Manufacturer**: Realtek Semiconductor Corp.
- **License**: GNU General Public License (GPL)

---

## Lihat Juga

- [README.md](README.md) - Dokumentasi utama driver
- [Linux Kernel Documentation](https://www.kernel.org/doc/)
- [GitHub - RTL8852AU](https://github.com/lwfinger/rtw88) (unofficial mirror)

---

**Last Updated**: February 19, 2026  
**Tested on**: Linux kernel 6.17.0-14-generic (Ubuntu 24.04 LTS)


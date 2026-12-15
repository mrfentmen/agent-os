# AIR-INSTALL.md — 2012 MacBook Air → AgentOS (Debian 12)

Do all prep ON your current Mac (/Users/test). Install ON the 2012 Air.
Your current Mac is never touched except to make USB + copy files.

## 0. Which Air? Check
MacBookAir5,1 (11") or 5,2 (13") — Ivy Bridge i5-3317U/3427U, 4 or 8GB RAM,
64/128/256/512GB Apple mSATA SSD. Any is fine. 4GB works headless.

Plug Air into power. You'll need: USB 8GB+ stick, Ethernet dongle OR phone
USB-tether fallback if Broadcom WiFi misbehaves during install, external
backup of anything on Air you want (install wipes disk if you choose).

## 1. Download Debian (on current Mac)
Get firmware-included netinst (includes Broadcom brcm80211):
- firmware-12.10.0-amd64-netinst.iso (~700MB)
from https://cdimage.debian.org/cdimage/unofficial/non-free/cd-including-firmware/12.10.0+nonfree/amd64/iso-cd/

Verify: shasum -a 512 ISO, compare to SHA512SUMS on same page.

## 2. Make boot USB (on current Mac)
Find stick: diskutil list — e.g. /dev/disk4 (NOT disk0/disk1).
```sh
diskutil unmountDisk /dev/disk4
sudo dd if=~/Downloads/firmware-12.10.0-amd64-netinst.iso of=/dev/disk4 bs=4m status=progress
diskutil eject /dev/disk4
```
Apple Silicon dd works fine for hybrid ISO.

Copy agent-os folder to 2nd USB stick (FAT32) or scp later:
Desktop/agent-os + Desktop/mcp-gateway + Desktop/hacker-stack/mcp-servers

## 3. Boot Air from USB
1. Plug USB, hold Option (⌥), power on Air, select "EFI Boot" (yellow USB).
2. Debian menu → Install (not Graphical — faster on HD4000).
3. Language/locale/keyboard → hostname: agentos-air → domain blank.
4. Network: Broadcom BCM4331/4360 should show with firmware ISO.
   If WiFi fails: plug iPhone via USB → USB-tether, or USB Ethernet.
5. Partition: Guided - entire disk. All files in one partition is fine.
   For 64GB SSD keep swap = 1GB only (we use zram instead).
6. Software selection: UNCHECK *all* — no Debian desktop, no GNOME, no print.
   Only check: SSH server + standard system utilities.
   This gives ~1.2GB text-only base — ideal.
7. GRUB → /dev/sda (Apple SSD). Reboot, remove USB.

## 4. First boot + base (on the Air)
Login as your user, then:
```sh
ip a  # check wifi/eth
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl git vim openssh-server
# copy agent-os in:
# from current Mac: scp -r ~/Desktop/agent-os agent@agentos-air:/tmp/
cd /tmp/agent-os
sudo ./scripts/install-air.sh
```

## 5. Mac-specific tweaks (auto in install-air.sh)
- broadcom-sta-dkms OR firmware-brcm80211 (tries both, keeps working one)
- applesmc + mbpfan for fan control (2012 Air runs hot headless)
- snd-hda-intel power_save, i915 modeset, fstrim.timer for Apple SSD
- TLP thermald earlyoom zram-tools
- Handle lid-close = ignore (server mode): logind HandleLidSwitch=ignore
- No docker by default on 4GB (podman optional flag)

## 6. Verify agent stack
```sh
systemctl status mcp-gateway  # :8931
ls /opt/agents /etc/agentos /home/agent/workspace
curl -s http://127.0.0.1:8931/mcp | head
```

Headless use: Tailscale or LAN ssh from main Mac:
ssh agent@agentos-air.local

## 7. Optional GUI later
If you want desktop on Air:
sudo apt install -y xfce4 xfce4-goodies lightdm
XFCE idles ~550MB — OK on 8GB, tight on 4GB. Headless still recommended.

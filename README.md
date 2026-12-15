# AgentOS v0.1 — AI-Agent-Native Linux for 2012 MacBook Air

Target: MacBookAir5,1 / 5,2 (Ivy Bridge i5, 4-8GB soldered RAM,
64-512GB Apple SSD, Intel HD4000, Broadcom WiFi). Headless-first.

THIS Mac (/Users/test) is untouched — only build files live here in
Desktop/agent-os/. Real install happens on the 2012 Air via USB.

## Why NOT Ubuntu 24.04 on 2012 Air

- GNOME + snapd idles ~1.6GB. On 4GB Air leaves nothing for node MCPs.
- Debian 12 Bookworm + no desktop idles ~300MB. Perfect for agents.
- Kernel 6.1 has Ivy Bridge / HD4000 / SATA TRIM solid.
- Bookworm ISOs include Broadcom non-free firmware now.

## Strategy: agent appliance

Run Air lid-closed as LAN server. SSH in from your main Mac.
Cline / Opencode / Freebuff run ON the Air, gateway :8931 via systemd.

- Base: Debian 12 netinst with firmware (firmware-12.10-amd64-netinst.iso)
- Desktop: NONE default. Optional xfce4 if you want GUI.
- Memory: zram 2GB lz4 + earlyoom, no docker default
- Disk: ~7GB install, fine even on 64GB SSD + fstrim
- Power: TLP + thermald, lid-close = ignore (server mode)

## Layout
- AIR-INSTALL.md — USB from this Mac → Option-boot → Debian steps
- scripts/install-air.sh — run ONCE on fresh Debian Air
- system/mcp-gateway.service — systemd daemon :8931
- workspace-template/AGENTS.md — fixed-path contract for agents
- iso-build/ — optional remaster later, use stock Debian ISO for now

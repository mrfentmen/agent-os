#!/bin/bash
# install-air.sh — run ONCE on fresh Debian 12 2012 MacBook Air as sudo.
# Lightweight agent appliance: no desktop, zram, TLP, gateway daemon.
set -euo pipefail
AGENT_USER="${SUDO_USER:-agent}"
REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "[1/7] base + firmware for 2012 Air"
apt-get update -y
apt-get install -y python3 python3-venv python3-pip nodejs npm git curl \
  openssh-server tmux ripgrep sqlite3 zram-tools earlyoom tlp thermald \
  mbpfan lm-sensors fstrim ethtool wireless-tools \
  firmware-brcm80211 broadcom-sta-dkms 2>/dev/null || \
  apt-get install -y firmware-brcm80211 || true

echo "[2/7] agent user + fixed paths"
id "$AGENT_USER" >/dev/null 2>&1 || useradd -m -s /bin/bash "$AGENT_USER"
mkdir -p /opt/agents /etc/agentos /home/$AGENT_USER/workspace
chown -R $AGENT_USER:$AGENT_USER /opt/agents /home/$AGENT_USER/workspace
# scoped passwordless sudo: only systemctl + apt (not ALL)
echo "$AGENT_USER ALL=(ALL) NOPASSWD: /bin/systemctl, /usr/bin/apt, /usr/bin/apt-get" > /etc/sudoers.d/agentos
chmod 440 /etc/sudoers.d/agentos

echo "[3/7] lightweight tuning"
# zram 2GB lz4 — critical for 4GB Air
cat > /etc/default/zramswap <<'EOF'
ALGO=lz4
PERCENT=50
PRIORITY=100
EOF
systemctl enable zramswap 2>/dev/null || systemctl enable zram-tools || true
systemctl enable earlyoom tlp thermald mbpfan fstrim.timer || true
# lid-close = ignore (headless server mode)
mkdir -p /etc/systemd/logind.conf.d
echo -e "[Login]\nHandleLidSwitch=ignore\nHandleLidSwitchDocked=ignore" > /etc/systemd/logind.conf.d/agentos.conf
# Apple SSD trim + noatime
systemctl enable fstrim.timer || true

echo "[4/7] agent runtimes (no docker on 4GB default)"
npm i -g opencode-ai @modelcontextprotocol/server-filesystem @modelcontextprotocol/server-memory || true
# copy gateway if bundled alongside repo
if [ -d "$REPO_DIR/../mcp-gateway" ]; then
  cp -r "$REPO_DIR/../mcp-gateway" /opt/agents/mcp-gateway
  chown -R $AGENT_USER:$AGENT_USER /opt/agents/mcp-gateway
fi
if [ ! -d /opt/agents/mcp-gateway ]; then
  mkdir -p /opt/agents/mcp-gateway
  echo '{"port":8931,"backends":[]}' > /opt/agents/mcp-gateway/backends.json
  chown -R $AGENT_USER:$AGENT_USER /opt/agents/mcp-gateway
fi
# venv for gateway.py
sudo -u $AGENT_USER python3 -m venv /opt/agents/mcp-gateway/.venv 2>/dev/null || true
sudo -u $AGENT_USER /opt/agents/mcp-gateway/.venv/bin/pip install -q "mcp<2" uvicorn starlette || true

echo "[5/7] gateway systemd"
cp "$REPO_DIR/system/mcp-gateway.service" /etc/systemd/system/
systemctl daemon-reload
systemctl enable --now mcp-gateway || true

echo "[6/7] workspace seed + policy"
cp -rn "$REPO_DIR/workspace-template/"* /home/$AGENT_USER/workspace/ 2>/dev/null || true
chown -R $AGENT_USER:$AGENT_USER /home/$AGENT_USER/workspace
cat > /etc/agentos/scope.json <<'EOF'
{"engagement":"agentos-local","authorized":true,"domains":[],"cidrs":["127.0.0.0/8","10.0.0.0/8","192.168.0.0/16"],"ports":{"allow":[22,80,443,8931],"deny":[25,465,587]},"expires":"2030-01-01T00:00:00Z"}
EOF

echo "[7/7] done"
systemctl status mcp-gateway --no-pager || true
free -h
echo "Gateway: http://127.0.0.1:8931/mcp  SSH: ssh $AGENT_USER@$(hostname).local"

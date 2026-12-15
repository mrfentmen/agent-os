#!/bin/bash
# AgentOS dev installer — run inside Ubuntu 24.04 VM/test box.
# Idempotent: safe to re-run.
set -euo pipefail
AGENT_USER="${SUDO_USER:-agent}"

echo "[1/6] base packages"
sudo apt-get update -y
sudo apt-get install -y python3 python3-venv python3-pip nodejs npm \
  git curl docker.io openssh-server tmux ripgrep fd-find sqlite3

echo "[2/6] agent user + dirs"
sudo useradd -m -s /bin/bash "$AGENT_USER" 2>/dev/null || true
sudo mkdir -p /opt/agents /etc/agentos /home/$AGENT_USER/workspace
sudo chown -R $AGENT_USER:$AGENT_USER /opt/agents /home/$AGENT_USER/workspace

echo "[3/6] agent tools"
sudo npm i -g opencode-ai @modelcontextprotocol/server-filesystem \
  @modelcontextprotocol/server-memory 2>/dev/null || true

echo "[4/6] mcp-gateway service"
sudo cp system/mcp-gateway.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now mcp-gateway || true

echo "[5/6] workspace seed"
cp -rn workspace-template/* /home/$AGENT_USER/workspace/ 2>/dev/null || true

echo "[6/6] done — gateway on :8931"
systemctl status mcp-gateway --no-pager || true

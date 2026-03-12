#!/bin/bash
set -e

SSH_PORT=2222

# --- Preflight: check for required Codespace secrets ---
if [ -z "$NGROK_AUTH_TOKEN" ]; then
  echo "ERROR: NGROK_AUTH_TOKEN secret not set."
  echo "Set it at: https://github.com/settings/codespaces -> Secrets"
  exit 1
fi

if [ -z "$SSH_PASSWORD" ]; then
  echo "ERROR: SSH_PASSWORD secret not set."
  echo "Set it at: https://github.com/settings/codespaces -> Secrets"
  exit 1
fi

# --- Install ngrok if missing ---
if ! command -v ngrok &> /dev/null; then
  echo "Installing ngrok..."
  curl -sSL https://bin.equinox.io/c/bNyj1mQVY4c/ngrok-v3-stable-linux-amd64.tgz \
    | sudo tar xz -C /usr/local/bin
fi

# --- Install openssh-server if missing ---
if ! command -v sshd &> /dev/null; then
  echo "Installing openssh-server..."
  sudo apt-get update -qq
  sudo apt-get install -qq -y openssh-server
fi

# --- Configure ngrok ---
ngrok config add-authtoken "$NGROK_AUTH_TOKEN"

# --- Set SSH password for codespace user ---
echo "codespace:$SSH_PASSWORD" | sudo chpasswd

# --- Configure sshd for password auth on our port ---
sudo mkdir -p /etc/ssh/sshd_config.d
cat <<EOF | sudo tee /etc/ssh/sshd_config.d/tunnel.conf > /dev/null
Port $SSH_PORT
PasswordAuthentication yes
KbdInteractiveAuthentication yes
EOF

sudo ssh-keygen -A 2>/dev/null || true
sudo mkdir -p /run/sshd

# --- Start sshd (skip if already running on our port) ---
if ! ss -tln | grep -q ":${SSH_PORT} "; then
  echo "Starting sshd on port $SSH_PORT..."
  sudo /usr/sbin/sshd -f /etc/ssh/sshd_config
fi

# --- Start ngrok (skip if already running) ---
if ! curl -s http://localhost:4040/api/tunnels &> /dev/null; then
  echo "Starting ngrok tunnel..."
  REPO_NAME=$(basename "$GITHUB_REPOSITORY" 2>/dev/null || basename "$(git -C /workspaces rev-parse --show-toplevel 2>/dev/null)" 2>/dev/null || hostname)
  ngrok tcp "$SSH_PORT" --metadata "$REPO_NAME" --log=stdout > /tmp/ngrok.log 2>&1 &
  sleep 3
fi

# --- Install Claude Code if missing ---
if ! command -v claude &> /dev/null; then
  echo "Installing Claude Code..."
  npm install -g @anthropic-ai/claude-code
fi

# --- Claude Code: alias + Bedrock config ---
grep -q 'alias cc=' ~/.bashrc 2>/dev/null || \
  echo "alias cc='claude --effort max --dangerously-skip-permissions'" >> ~/.bashrc

# Write Bedrock env vars from Codespace secrets (if set)
if [ -n "$AWS_BEARER_TOKEN_BEDROCK" ]; then
  grep -q 'CLAUDE_CODE_USE_BEDROCK' ~/.bashrc 2>/dev/null || cat >> ~/.bashrc << EOF

# --- AWS Bedrock config for Claude Code ---
export CLAUDE_CODE_USE_BEDROCK=1
export AWS_BEARER_TOKEN_BEDROCK='$AWS_BEARER_TOKEN_BEDROCK'
export AWS_REGION='${AWS_REGION:-eu-north-1}'
export ANTHROPIC_MODEL='${ANTHROPIC_MODEL:-global.anthropic.claude-opus-4-6-v1}'
EOF
fi

# --- Print connection info ---
bash "$(dirname "$0")/../connect.sh"

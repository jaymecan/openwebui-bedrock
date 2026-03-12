#!/bin/bash
# Print the current ngrok SSH connection info.
# Run this anytime to get the A-Shell command.

TUNNEL_JSON=$(curl -s http://localhost:4040/api/tunnels 2>/dev/null)

if [ -z "$TUNNEL_JSON" ] || ! echo "$TUNNEL_JSON" | python3 -c "import sys,json; json.load(sys.stdin)" &>/dev/null; then
  echo "Tunnel not running. Start it with: bash .devcontainer/start-ssh-tunnel.sh"
  exit 1
fi

PUBLIC_URL=$(echo "$TUNNEL_JSON" | python3 -c "
import sys, json
tunnels = json.load(sys.stdin).get('tunnels', [])
if tunnels:
    print(tunnels[0]['public_url'])
")

if [ -z "$PUBLIC_URL" ]; then
  echo "No active tunnel found."
  exit 1
fi

HOST=$(echo "$PUBLIC_URL" | sed 's|tcp://||' | cut -d: -f1)
PORT=$(echo "$PUBLIC_URL" | sed 's|tcp://||' | cut -d: -f2)

echo ""
echo "========================================="
echo "  SSH TUNNEL READY"
echo "========================================="
echo ""
echo "  Host: $HOST"
echo "  Port: $PORT"
echo "  User: codespace"
echo ""
echo "  A-Shell command:"
echo "  ssh -o User=codespace $HOST -p $PORT"
echo ""
echo "========================================="

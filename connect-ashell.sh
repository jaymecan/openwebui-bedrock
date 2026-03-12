#!/bin/sh
# A-Shell (iOS) -> Codespace auto-connect script
# Copy this to your iPad and replace YOUR_NGROK_API_KEY with your real key.
# Then run: sh connect-ashell.sh

NGROK_API_KEY="YOUR_NGROK_API_KEY"

RESPONSE=$(curl -s -H "Authorization: Bearer $NGROK_API_KEY" -H "Ngrok-Version: 2" https://api.ngrok.com/endpoints)

if [ -z "$RESPONSE" ]; then
  echo "Error: no response from ngrok API. Check your API key."
  exit 1
fi

# Try python3 first, fall back to grep/sed
if command -v python3 >/dev/null 2>&1; then
  ADDR=$(echo "$RESPONSE" | python3 -c "
import sys, json
data = json.load(sys.stdin)
for ep in data.get('endpoints', []):
    if ep.get('proto') == 'tcp':
        print(ep['public_url'].replace('tcp://', ''))
        break
")
else
  ADDR=$(echo "$RESPONSE" | grep -o '"public_url":"tcp://[^"]*"' | head -1 | sed 's/"public_url":"tcp:\/\///;s/"//')
fi

if [ -z "$ADDR" ]; then
  echo "Error: no TCP tunnel found. Is the codespace running?"
  exit 1
fi

HOST=$(echo "$ADDR" | cut -d: -f1)
PORT=$(echo "$ADDR" | cut -d: -f2)

echo "Connecting to $HOST port $PORT..."
ssh -o User=codespace "$HOST" -p "$PORT"

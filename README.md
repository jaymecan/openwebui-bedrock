# Codespace + Claude Code Template

A GitHub Codespace template that auto-configures SSH access via ngrok and installs Claude Code (AWS Bedrock) on startup. Connect from anywhere — including A-Shell on iOS.

## What it does

On codespace start, the devcontainer automatically:
- Installs and starts an **ngrok TCP tunnel** for SSH access
- Installs **Claude Code** via npm
- Configures the `cc` alias (`claude --effort max --dangerously-skip-permissions`)
- Injects **AWS Bedrock** env vars from Codespace secrets

## Required Codespace Secrets

Set these at [github.com/settings/codespaces](https://github.com/settings/codespaces) → Secrets:

| Secret | Description |
|--------|-------------|
| `NGROK_AUTH_TOKEN` | Your ngrok auth token |
| `SSH_PASSWORD` | Password for SSH access |
| `AWS_BEARER_TOKEN_BEDROCK` | AWS Bedrock bearer token |
| `AWS_REGION` | AWS region (e.g. `eu-north-1`) |
| `ANTHROPIC_MODEL` | Model ID (e.g. `global.anthropic.claude-opus-4-6-v1`) |

## Connecting from A-Shell (iOS)

Create `c.py` on your iPhone by pasting this into A-Shell (replace `YOUR_NGROK_API_KEY`):

```
python3 -c "import base64;open('c.py','wb').write(base64.b64decode('aW1wb3J0IGpzb24sIG9zLCBzeXMKCktFWSA9ICJZT1VSX05HUk9LX0FQSV9LRVkiClVSTCA9ICJodHRwczovL2FwaS5uZ3Jvay5jb20vZW5kcG9pbnRzIgoKciA9IG9zLnBvcGVuKGYiY3VybCAtcyAtSCAnQXV0aG9yaXphdGlvbjogQmVhcmVyIHtLRVl9JyAtSCAnTmdyb2stVmVyc2lvbjogMicge1VSTH0iKS5yZWFkKCkKdHJ5OgogICAgZGF0YSA9IGpzb24ubG9hZHMocikKZXhjZXB0OgogICAgcHJpbnQoIkVycm9yOiBubyByZXNwb25zZSBmcm9tIG5ncm9rIEFQSS4iKQogICAgc3lzLmV4aXQoMSkKCmZvciBlcCBpbiBkYXRhLmdldCgiZW5kcG9pbnRzIiwgW10pOgogICAgaWYgZXAuZ2V0KCJwcm90byIpID09ICJ0Y3AiOgogICAgICAgIGFkZHIgPSBlcFsicHVibGljX3VybCJdLnJlcGxhY2UoInRjcDovLyIsICIiKQogICAgICAgIGhvc3QsIHBvcnQgPSBhZGRyLnNwbGl0KCI6IikKICAgICAgICBwcmludChmIkNvbm5lY3RpbmcgdG8ge2hvc3R9IHBvcnQge3BvcnR9Li4uIikKICAgICAgICBvcy5zeXN0ZW0oZiJzc2ggLW8gVXNlcj1jb2Rlc3BhY2Uge2hvc3R9IC1wIHtwb3J0fSIpCiAgICAgICAgc3lzLmV4aXQoKQoKcHJpbnQoIk5vIFRDUCB0dW5uZWwgZm91bmQuIElzIHRoZSBjb2Rlc3BhY2UgcnVubmluZz8iKQo='))"
```

Then connect anytime with: `python3 c.py`

## Usage

1. Create a new repo from this template
2. Set the required Codespace secrets
3. Open in a codespace
4. Connect via SSH or A-Shell
5. Run `cc` to start Claude Code

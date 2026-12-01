#!/bin/bash
# Copies statusline.sh to ~/.claude and points Claude Code's statusLine at it.
# Keeps a backup of settings.json. Needs jq.
set -euo pipefail

dir="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
settings="$dir/settings.json"
here="$(cd "$(dirname "$0")" && pwd)"

mkdir -p "$dir"
cp "$here/statusline.sh" "$dir/statusline.sh"
chmod +x "$dir/statusline.sh"

if [ ! -f "$settings" ]; then
  echo '{}' > "$settings"
fi

current="$(jq -r '.statusLine.command // empty' "$settings")"
if [ -n "$current" ] && [ "$current" != "$dir/statusline.sh" ]; then
  echo "settings.json already has a statusLine command:"
  echo "  $current"
  echo "Left it unchanged. See the README for how to run both."
  exit 0
fi

cp "$settings" "$settings.bak"
jq --arg cmd "$dir/statusline.sh" '.statusLine = {type: "command", command: $cmd}' "$settings.bak" > "$settings"
echo "Installed. Restart Claude Code to see the status line."

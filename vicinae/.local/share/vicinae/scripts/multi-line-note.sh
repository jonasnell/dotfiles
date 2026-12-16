#!/usr/bin/env bash
# @vicinae.schemaVersion 1
# @vicinae.title Multi-Line Note
# @vicinae.packageName Telegram
# @vicinae.description Write a multi-line note in Neovim and send to Telegram
# @vicinae.mode silent
# @vicinae.icon 📝

DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/vicinae"
source "$DATA_DIR/secrets.env" 2>/dev/null || { echo "Missing secrets.env"; exit 1; }

DRAFT="$DATA_DIR/draft.md"
kitty -- "${EDITOR:-nvim}" "$DRAFT" >/dev/null 2>&1

if ! grep -q '[^[:space:]]' "$DRAFT" 2>/dev/null; then
  rm -f "$DRAFT"
  echo "Cancelled"
  exit 0
fi

RESPONSE=$(curl -sS --max-time 10 -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
  -F "chat_id=${CHAT_ID}" \
  -F "text=<${DRAFT}" 2>&1)

if grep -q '"ok":true' <<< "$RESPONSE"; then
  rm -f "$DRAFT"
  echo "Note sent"
else
  if command -v jq >/dev/null 2>&1; then
    ERROR=$(jq -r '.description // empty' <<< "$RESPONSE" 2>/dev/null)
  else
    ERROR=$(sed -n 's/.*"description":"\([^"]*\)".*/\1/p' <<< "$RESPONSE")
  fi

  MSG="${ERROR:-$RESPONSE}"
  MSG="${MSG#Bad Request: }"
  echo "Draft saved: ${MSG:0:45}"
fi

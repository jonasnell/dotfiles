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
wezterm start --always-new-process -- "${EDITOR:-nvim}" "$DRAFT" >/dev/null 2>&1

if ! grep -q '[^[:space:]]' "$DRAFT" 2>/dev/null; then
  rm -f "$DRAFT"
  echo "Cancelled"
  exit 0
fi

RESPONSE=$(curl -s --max-time 10 -X POST "https://api.telegram.org/bot${BOT_TOKEN}/sendMessage" \
  -F "chat_id=${CHAT_ID}" \
  -F "text=<${DRAFT}")

if grep -q '"ok":true' <<< "$RESPONSE"; then
  rm -f "$DRAFT"
  echo "Note sent"
else
  echo "Failed to send note (draft saved)"
fi

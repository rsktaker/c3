#!/usr/bin/env bash
# Restore the Dock plist saved by set-as-default.sh.
set -euo pipefail

BACKUP="$HOME/Library/Preferences/com.apple.dock.plist.before-c3"
if [[ ! -f "$BACKUP" ]]; then
  echo "No backup found at $BACKUP" >&2
  exit 1
fi

cp "$BACKUP" "$HOME/Library/Preferences/com.apple.dock.plist"
killall cfprefsd 2>/dev/null || true
killall Dock
echo "Dock restored from $BACKUP"

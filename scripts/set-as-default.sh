#!/usr/bin/env bash
# Swap the "Google Chrome" entry in your Dock for "Chrome (Quiet)".
# Backs up your Dock plist first. Reverse with restore-dock.sh.
set -euo pipefail

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "macOS only." >&2
  exit 1
fi

if [[ ! -d "/Applications/Chrome (Quiet).app" ]]; then
  echo "/Applications/Chrome (Quiet).app not found. Run install.sh first." >&2
  exit 1
fi

BACKUP="$HOME/Library/Preferences/com.apple.dock.plist.before-c3"
if [[ ! -f "$BACKUP" ]]; then
  cp "$HOME/Library/Preferences/com.apple.dock.plist" "$BACKUP"
  echo "Backed up Dock plist to $BACKUP"
fi

/usr/bin/python3 - <<'PY'
import plistlib, subprocess, urllib.parse
from pathlib import Path

p = Path.home() / "Library/Preferences/com.apple.dock.plist"
with p.open("rb") as f:
    dock = plistlib.load(f)

apps = dock.get("persistent-apps", [])
chrome_url = "file:///Applications/Google%20Chrome.app/"
quiet_url  = "file:///Applications/Chrome%20(Quiet).app/"

changed = False
for entry in apps:
    tile = entry.get("tile-data", {})
    file_data = tile.get("file-data", {})
    url = file_data.get("_CFURLString", "")
    label = tile.get("file-label", "")
    if url == chrome_url or label == "Google Chrome":
        file_data["_CFURLString"] = quiet_url
        tile["file-label"] = "Chrome (Quiet)"
        changed = True

if not changed:
    print("No Google Chrome entry found in Dock — nothing to swap.")
else:
    with p.open("wb") as f:
        plistlib.dump(dock, f)
    subprocess.run(["killall", "Dock"], check=True)
    print("Dock updated and restarted.")
PY

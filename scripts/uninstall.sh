#!/usr/bin/env bash
set -euo pipefail
APP="/Applications/Chrome (Quiet).app"
if [[ -d "$APP" ]]; then
  rm -rf "$APP"
  echo "Removed $APP"
else
  echo "$APP not present"
fi
echo "If you swapped your Dock, run scripts/restore-dock.sh to put Google Chrome back."

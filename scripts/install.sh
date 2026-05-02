#!/usr/bin/env bash
set -euo pipefail

REPO="rsktaker/c3"
APP="Chrome (Quiet).app"
DEST="/Applications"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "C³ is macOS-only." >&2
  exit 1
fi

if [[ ! -d "/Applications/Google Chrome.app" ]]; then
  echo "Google Chrome.app not found in /Applications. Install Chrome first." >&2
  exit 1
fi

echo "Fetching latest C³ release..."
URL=$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" \
  | grep -o '"browser_download_url": *"[^"]*\.zip"' \
  | head -1 | cut -d'"' -f4)

if [[ -z "$URL" ]]; then
  echo "No release zip found on $REPO." >&2
  exit 1
fi

echo "Downloading $URL"
curl -fsSL "$URL" -o "$TMP/c3.zip"

echo "Unpacking..."
unzip -q "$TMP/c3.zip" -d "$TMP"

if [[ ! -d "$TMP/$APP" ]]; then
  echo "Release zip did not contain '$APP'." >&2
  exit 1
fi

# Strip the quarantine xattr so Gatekeeper accepts the ad-hoc signature.
xattr -cr "$TMP/$APP"

if [[ -d "$DEST/$APP" ]]; then
  echo "Replacing existing $DEST/$APP"
  rm -rf "$DEST/$APP"
fi

mv "$TMP/$APP" "$DEST/"

echo
echo "Installed: $DEST/$APP"
echo "Launch with:  open '$DEST/$APP'"
echo "Or run:       ~/Documents/c3/scripts/set-as-default.sh   to swap your Dock icon."

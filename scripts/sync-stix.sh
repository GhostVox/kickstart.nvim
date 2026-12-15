#!/bin/sh
# Refresh themes/stix.json from https://github.com/GhostVox/Stix.
set -e
dest="$(cd "$(dirname "$0")/.." && pwd)/themes/stix.json"
tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
curl -fsSL https://raw.githubusercontent.com/GhostVox/Stix/master/themes/subliminal-zed.json -o "$tmp"
mv "$tmp" "$dest"
chmod 644 "$dest"
echo "Updated $dest"

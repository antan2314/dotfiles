#!/usr/bin/env bash
# Installs a pinned Krohnkite release (KWin 6 dwm-style tiling script).
# The project moved from GitHub (now archived) to Codeberg in Dec 2025.
# 0.9.10.0 is the first release with KWin 6.7 per-screen virtual desktop support.
set -euo pipefail

VERSION="0.9.10.0"
FILE="krohnkite-${VERSION}_d900ce4.kwinscript"
SHA256="7fe9b1af925061577004e8e46be17c014d081f06891779f1db72b9361dfcad40"
URL="https://codeberg.org/anametologin/Krohnkite/releases/download/${VERSION}/${FILE}"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/$FILE" "$URL"
echo "$SHA256  $tmp/$FILE" | sha256sum -c -

# -u upgrades in place if it's already installed; -i installs fresh.
if kpackagetool6 -t KWin/Script -s krohnkite >/dev/null 2>&1; then
    kpackagetool6 -t KWin/Script -u "$tmp/$FILE"
else
    kpackagetool6 -t KWin/Script -i "$tmp/$FILE"
fi

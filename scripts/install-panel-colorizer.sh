#!/usr/bin/env bash
# Installs a pinned Panel Colorizer release (paints the bar's flat #16181c background).
# Same .plasmoid the KDE Store serves; QML only, the optional C++ plugin isn't needed.
set -euo pipefail

VERSION="8.0.0"
FILE="plasmoid-panel-colorizer-v${VERSION}.plasmoid"
SHA256="93f737af4d6291f2c84800090258c77511270817d7a5ecc56de45a6af966b2ee"
URL="https://github.com/luisbocanegra/plasma-panel-colorizer/releases/download/v${VERSION}/${FILE}"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/$FILE" "$URL"
echo "$SHA256  $tmp/$FILE" | sha256sum -c -

if kpackagetool6 -t Plasma/Applet -s luisbocanegra.panel.colorizer >/dev/null 2>&1; then
    kpackagetool6 -t Plasma/Applet -u "$tmp/$FILE"
else
    kpackagetool6 -t Plasma/Applet -i "$tmp/$FILE"
fi

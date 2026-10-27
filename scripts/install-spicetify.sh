#!/usr/bin/env bash
# Installs a pinned spicetify (Spotify theming CLI) into ~/.spicetify, linked from ~/.local/bin.
# Not in Fedora's repos. Supports Spotify for Linux 1.2.14 -> 1.3.4 (release notes).
set -euo pipefail

VERSION="2.46.4"
FILE="spicetify-${VERSION}-linux-amd64.tar.gz"
SHA256="61216076ef40eb46e57716b2f68ae9e5281e1c440e67ae34013facdb25300cfd"
URL="https://github.com/spicetify/cli/releases/download/v${VERSION}/${FILE}"
DEST="$HOME/.spicetify"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/$FILE" "$URL"
echo "$SHA256  $tmp/$FILE" | sha256sum -c -
rm -rf "$DEST"
mkdir -p "$DEST"
tar -xzf "$tmp/$FILE" -C "$DEST"
ln -sfn "$DEST/spicetify" "$HOME/.local/bin/spicetify"
spicetify --version

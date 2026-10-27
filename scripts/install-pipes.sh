#!/usr/bin/env bash
# Installs pipes.sh (animated pipes screensaver) into ~/.local/bin. Not in Fedora's repos.
# Pinned to the last commit on master (2018; the project is finished, not abandoned).
# The palette flags live in the `pipes` wrapper (bin package), not here.
set -euo pipefail

COMMIT="581792d4e0ea51e15889ba14a85db1bc9727b83d"
SHA256="59ba9cdb0620054e80fb0af981a6ecbe24478a35548dc356f0db082c3dd89de0"
URL="https://raw.githubusercontent.com/pipeseroni/pipes.sh/${COMMIT}/pipes.sh"
DEST="$HOME/.local/bin/pipes.sh"

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT

curl -fsSL -o "$tmp" "$URL"
echo "$SHA256  $tmp" | sha256sum -c -
install -D -m 755 "$tmp" "$DEST"
echo "installed $DEST"

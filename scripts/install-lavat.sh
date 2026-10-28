#!/usr/bin/env bash
# Builds lavat (the lava lamp in `toys`) into ~/.local/bin. Not in Fedora's repos.
# Pinned to the last commit on master (2026-01-27). Two files: lavat.c and the termbox.h it includes.
# Needs a C compiler (gcc). The palette flags live in `toys` (bin package), not here.
set -euo pipefail

COMMIT="b354ec8c4091e5eed28fd0757ea665132c210546"
BASE="https://raw.githubusercontent.com/AngelJumbo/lavat/${COMMIT}"
DEST="$HOME/.local/bin/lavat"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL -o "$tmp/lavat.c" "$BASE/lavat.c"
curl -fsSL -o "$tmp/termbox.h" "$BASE/termbox.h"
sha256sum -c - <<EOF
9cf75260043cb6dc2c62c84b185e7fcb33fb3fa2c38ad1ecfa7cc051368d3363  $tmp/lavat.c
0ebef83bf8acfacea1cfc8ed78886eb46bd28f915e1217c07577bf08801a95b8  $tmp/termbox.h
EOF
cc -O2 "$tmp/lavat.c" -o "$tmp/lavat" -lm
install -D -m 755 "$tmp/lavat" "$DEST"
echo "installed $DEST"

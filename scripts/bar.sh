#!/usr/bin/env bash
# Rebuilds the top bar on every screen (see bar.js). Removes all other panels, unless
# --keep-bottom is given, which leaves bottom panels in place as a safety net.
# Needs: stow kde-bar, scripts/install-panel-colorizer.sh
set -euo pipefail

keep=false
[[ "${1:-}" == "--keep-bottom" ]] && keep=true

js="const KEEP_BOTTOM = $keep;
$(cat "$(dirname "$0")/bar.js")"
qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$js"

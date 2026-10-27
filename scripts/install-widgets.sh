#!/usr/bin/env bash
# Installs or updates the bar widgets in ~/dotfiles/plasmoids. They're copied, not stowed:
# Plasma rejects widget files that are symlinks pointing outside the widget's own folder.
# After editing a widget, re-run this and then scripts/bar.sh so Plasma loads the new copy.
set -euo pipefail
cd "$(dirname "$0")/../plasmoids"

installed="$(kpackagetool6 -t Plasma/Applet -l)"
for dir in */; do
    id="${dir%/}"
    # Check the installed list, not `kpackagetool6 -s`: run from here, -s finds the folder itself.
    if grep -qx "$id" <<<"$installed"; then
        kpackagetool6 -t Plasma/Applet -u "$id"
    else
        kpackagetool6 -t Plasma/Applet -i "$id"
    fi
done

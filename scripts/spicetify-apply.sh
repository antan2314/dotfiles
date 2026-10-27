#!/usr/bin/env bash
# Points spicetify at the Flatpak Spotify and applies the GruvboxOrange theme.
#
# Needs (once, and again after every Spotify Flatpak update, which restores root ownership):
#   pkexec sh -c 'D=/var/lib/flatpak/app/com.spotify.Client/x86_64/stable/active/files/extra/share/spotify; chmod a+wr "$D" && chmod -R a+wr "$D/Apps"'
# The Snap Spotify can't be themed: it's a read-only image.
set -euo pipefail

spotify="/var/lib/flatpak/app/com.spotify.Client/x86_64/stable/active/files/extra/share/spotify"
prefs="$HOME/.var/app/com.spotify.Client/config/spotify/prefs"

[[ -w "$spotify/Apps" ]] || { echo "Spotify folder isn't writable yet; run the pkexec line at the top of this script." >&2; exit 1; }
[[ -f "$prefs" ]] || { echo "No Flatpak Spotify prefs yet; open the Flatpak Spotify once and log in." >&2; exit 1; }

spicetify config \
    spotify_path "$spotify" \
    prefs_path "$prefs" \
    current_theme GruvboxOrange \
    color_scheme dark \
    inject_css 1 \
    replace_colors 1

# `backup apply` saves pristine files first; after a Spotify update the old backup is stale,
# so spicetify asks to re-backup, which `backup apply` also handles.
spicetify backup apply

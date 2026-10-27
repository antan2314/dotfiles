#!/usr/bin/env bash
# Applies the KDE settings that can't be symlinked (KDE rewrites its own rc files; see README).
# Safe to re-run. Run `stow` for the packages first so the files below exist.
set -euo pipefail

# --- Phase 1: colors, Plasma style, wallpaper ---

# The "default" Plasma style (Breeze) draws panels and popups in the active color scheme.
# Nordic and breeze-dark have their own fixed colors, so they'd ignore GruvboxOrange.
plasma-apply-desktoptheme default

# If GruvboxOrange is already active this is a no-op, even if the .colors file changed.
# After editing the file, apply another scheme (e.g. BreezeDark) and then this one again.
plasma-apply-colorscheme GruvboxOrange

plasma-apply-wallpaperimage "$HOME/.local/share/wallpapers/gruv.jpg"

# --- Phase 2: Krohnkite tiling (run scripts/install-krohnkite.sh first) ---

# Global shortcuts live inside KWin on Wayland, so editing kglobalshortcutsrc directly
# gets overwritten. Change them over D-Bus instead.
# A key is (ai): Qt key code + 3 zeros (unused chord slots).
# Qt modifiers: Meta=0x10000000 Shift=0x02000000. Keys: Escape=0x01000000 D=0x44 ScreenSaver=0x010000BA
set_keys() {  # set_keys <component> <action> <count> [4 ints per key...]
    busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel \
        setForeignShortcutKeys 'asa(ai)' 4 "$1" "$2" "" "" "${@:3}"
}
# Free Meta+L, Meta+D, Meta+T for Krohnkite (focus right, decrease master, tile layout).
set_keys ksmserver "Lock Session" 2  4 $((0x11000000)) 0 0 0  4 $((0x010000BA)) 0 0 0  # Meta+Esc, Screensaver key
set_keys kwin "Show Desktop" 1  4 $((0x12000044)) 0 0 0  # Meta+Shift+D
set_keys kwin "Edit Tiles" 0  # KWin's own tile editor: unbound, it fights Krohnkite

k() { kwriteconfig6 --file kwinrc --group Script-krohnkite --key "$1" "$2"; }
# 6px gaps between windows and at every screen edge.
for side in Left Right Top Bottom Between; do k "screenGap$side" 6; done
# dwm's three layouts: tile (default), monocle, floating. Order 0 disables a layout.
k tileLayoutOrder 1
k monocleLayoutOrder 2
k floatingLayoutOrder 3
for l in threeColumn spiral quarter stacked columns spread stair binaryTree cascade; do
    k "${l}LayoutOrder" 0
done

kwriteconfig6 --file kwinrc --group Plugins --key krohnkiteEnabled true
qdbus-qt6 org.kde.KWin /KWin reconfigure

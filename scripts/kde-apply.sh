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

# Lock screen: same wallpaper. Its layout is Plasma's standard one (Nordic-darker ships none),
# which follows the color scheme. The greeter runs as you, so it can read the dotfiles link.
for key in Image PreviewImage; do
    kwriteconfig6 --file kscreenlockerrc --group Greeter --group Wallpaper --group org.kde.image --group General \
        --key "$key" "file://$HOME/.local/share/wallpapers/gruv.jpg"
done

# No splash screen after login (it was Nordic's): straight to the desktop.
kwriteconfig6 --file ksplashrc --group KSplash --key Engine none
kwriteconfig6 --file ksplashrc --group KSplash --key Theme None
# Hide "Switch User" (lock screen, logout screen, KRunner). This PC has one user, and with
# auto-login SDDM starts the second login screen on tty1, which your session still holds: it
# crashes and the display freezes until a hard reset. Plasma checks action/start_new_session.
kwriteconfig6 --file kdeglobals --group "KDE Action Restrictions" --key action/start_new_session false
# The login screen (SDDM) needs root: see scripts/sddm-apply.sh.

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

# KWin's Quick Tile (Meta+Arrow) moves a window, then Krohnkite snaps it back: unbind it,
# and give the arrows to Krohnkite's "move window" actions next to Meta+Shift+H/J/K/L.
# Keys: H=0x48 J=0x4A K=0x4B L=0x4C, Left=0x01000012 Up=0x01000013 Right=0x01000014 Down=0x01000015
for dir in Left Right Top Bottom; do set_keys kwin "Window Quick Tile $dir" 0; done
set_keys kwin KrohnkiteShiftLeft  2  4 $((0x12000048)) 0 0 0  4 $((0x11000012)) 0 0 0  # Meta+Shift+H, Meta+Left
set_keys kwin KrohnkiteShiftRight 2  4 $((0x1200004C)) 0 0 0  4 $((0x11000014)) 0 0 0  # Meta+Shift+L, Meta+Right
set_keys kwin KrohnkiteShiftUp    2  4 $((0x1200004B)) 0 0 0  4 $((0x11000013)) 0 0 0  # Meta+Shift+K, Meta+Up
set_keys kwin KrohnkiteShiftDown  2  4 $((0x1200004A)) 0 0 0  4 $((0x11000015)) 0 0 0  # Meta+Shift+J, Meta+Down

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

# --- Phase 3: borders (stow kde-decoration first) ---

d() { kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key "$1" "$2"; }
# Aurorae v2 is KWin's C++ engine for SVG decoration themes.
d library org.kde.kwin.aurorae.v2
d theme __aurorae__svg__GruvboxOrange
# Aurorae clamps side borders to the chosen size: Tiny = 1-4px, so our 2px survives.
# Auto would let the decoration pick its own size instead.
d BorderSize Tiny
d BorderSizeAuto false

# --- Phase 4: desktops for the bar's tags, Meta key ---

# Four desktops, one per tag icon in the dwmtags widget. Names show in KRunner/Overview.
# (The monitor tiles live on desktop 1's right screen, so there's no separate "mon" desktop.)
vdm=(org.kde.KWin /VirtualDesktopManager org.kde.KWin.VirtualDesktopManager)
names=(term web chat music)
count=$(busctl --user get-property "${vdm[@]}" count | awk '{print $2}')
for ((i = count; i < ${#names[@]}; i++)); do
    busctl --user call "${vdm[@]}" createDesktop us "$i" "${names[$i]}"
done
# `desktops` prints: a(uss) N  index "id" "name"  index "id" "name" ...
desktop_ids() { busctl --user get-property "${vdm[@]}" desktops | grep -o '"[0-9a-f-]\{36\}"' | tr -d '"'; }
mapfile -t ids < <(desktop_ids)
for ((i = ${#ids[@]} - 1; i >= ${#names[@]}; i--)); do # extras; their windows move to a neighbor
    busctl --user call "${vdm[@]}" removeDesktop s "${ids[$i]}"
done
mapfile -t ids < <(desktop_ids)
for i in "${!names[@]}"; do
    busctl --user call "${vdm[@]}" setDesktopName ss "${ids[$i]}" "${names[$i]}"
done

# Tapping Meta alone opens KRunner (like dwm's dmenu). In Plasma 6.7 a lone-modifier tap is an
# ordinary global shortcut (Qt::Key_Meta = 0x01000022); kwinrc's old [ModifierOnlyShortcuts]
# group is no longer read. The app launcher held Meta, but its widget left with the old dock.
kwriteconfig6 --file kwinrc --group ModifierOnlyShortcuts --key Meta --delete  # obsolete, from an earlier run
# F-keys are 0x01000030 + n-1 (F1=0x01000030); plain 0x30 would be the digit 0.
set_keys plasmashell "activate application launcher" 1  4 $((0x08000000 | 0x01000030)) 0 0 0  # keep Alt+F1, drop Meta
# KRunner: Meta, plus its usual Alt+Space, Alt+F2 and the Search key. Flags 6 = SetPresent|NoAutoloading.
busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel setShortcutKeys 'asa(ai)u' \
    4 org.kde.krunner.desktop _launch KRunner KRunner \
    4  4 $((0x01000022)) 0 0 0  4 $((0x08000000 | 0x20)) 0 0 0  4 $((0x08000000 | 0x01000031)) 0 0 0  4 $((0x01000092)) 0 0 0 \
    6 >/dev/null  # Meta, Alt+Space, Alt+F2, Search

# --- Phase 5: kitty is the terminal ---

# Used by "Open Terminal Here" in Dolphin and other KDE apps.
kwriteconfig6 --file kdeglobals --group General --key TerminalApplication kitty
kwriteconfig6 --file kdeglobals --group General --key TerminalService kitty.desktop

# Launch keys. A component named "<app>.desktop" is a "service" component: KWin's shortcut
# service launches that app itself when the key is pressed.
# Return=0x01000004 T=0x54; Ctrl=0x04000000 Alt=0x08000000
set_keys org.kde.konsole.desktop _launch 0  # Konsole gives up Ctrl+Alt+T
# setForeignShortcutKeys only stores keys; a component created at runtime stays inactive, so
# KWin never listens for them. setShortcutKeys with flags 6 (SetPresent=2 | NoAutoloading=4)
# marks the action present, which activates it, the same way System Settings does it.
busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel setShortcutKeys 'asa(ai)u' \
    4 kitty.desktop _launch kitty "Launch kitty" \
    2  4 $((0x13000004)) 0 0 0  4 $((0x0C000054)) 0 0 0 \
    6 >/dev/null  # Meta+Shift+Return, Ctrl+Alt+T

# --- Phase 7: per-screen desktops, desktop keys and app rules ---

# Each screen has its own current desktop (KWin 6.7), like dwm's per-monitor tags: the right
# screen can keep showing the monitor tiles while the left one switches. Meta+N acts on the
# screen that has focus.
kwriteconfig6 --file kwinrc --group Windows --key PerOutputVirtualDesktops true

# dwm: Mod+N shows tag N, Mod+Shift+N sends the focused window there.
# Meta+1..5 belonged to the old dock's task manager entries; that widget is gone.
# Shift+digit types a symbol, and KDE may record "Meta+Shift+1" as "Meta+!", so the move keys
# get both forms (US layout: ! @ # $). Digits are 0x31..; F1 is 0x01000030.
shifted=(0x21 0x40 0x23 0x24)
for n in 1 2 3 4; do
    set_keys plasmashell "activate task manager entry $n" 0
    digit=$((0x30 + n))
    # keep KDE's own Ctrl+F1..F4 as well
    set_keys kwin "Switch to Desktop $n" 2  4 $((0x10000000 | digit)) 0 0 0  4 $((0x04000000 | (0x01000030 + n - 1))) 0 0 0
    set_keys kwin "Window to Desktop $n" 2  4 $((0x12000000 | digit)) 0 0 0  4 $((0x10000000 | ${shifted[n - 1]})) 0 0 0
done
# Desktop 5 ("mon") was removed; free its keys.
set_keys plasmashell "activate task manager entry 5" 0
set_keys kwin "Switch to Desktop 5" 0
set_keys kwin "Window to Desktop 5" 0

# Window rules (~/.config/kwinrulesrc): apps open on their desktop. "Apply initially" (3), so
# you can still move them. Desktop ids differ per machine, so look them up by name.
desktop_id() { busctl --user get-property "${vdm[@]}" desktops | grep -o "\"[0-9a-f-]\{36\}\" \"$1\"" | cut -d'"' -f2; }
rule() { # rule <group> <description> <window class regex> <desktop name>
    local g=(--file kwinrulesrc --group "$1")
    kwriteconfig6 "${g[@]}" --key Description "$2"
    kwriteconfig6 "${g[@]}" --key wmclass "$3"
    kwriteconfig6 "${g[@]}" --key wmclassmatch 3        # 3 = regular expression
    kwriteconfig6 "${g[@]}" --key wmclasscomplete false # match the class alone
    kwriteconfig6 "${g[@]}" --key types 1               # normal windows, not dialogs
    kwriteconfig6 "${g[@]}" --key desktops "$(desktop_id "$4")"
    kwriteconfig6 "${g[@]}" --key desktopsrule 3        # 3 = apply initially
}
rule rice-web "rice: browsers on web" '^(zen-twilight|firefox)$' web
rule rice-chat "rice: Discord on chat" '^(discord|Discord)$' chat
rule rice-music "rice: Spotify on music" '^(spotify|Spotify)$' music
rule rice-monitor "rice: monitor windows on term (right screen: bin/monitor moves them)" '^monitor-' term
rule rice-codewall "rice: codewall on term" '^codewall$' term
# Keep rules made in System Settings; add ours to the list once.
existing="$(kreadconfig6 --file kwinrulesrc --group General --key rules)"
IFS=, read -r -a list <<<"$existing"
for r in rice-web rice-chat rice-music rice-monitor rice-codewall; do
    [[ ",$existing," == *",$r,"* ]] || list+=("$r")
done
kwriteconfig6 --file kwinrulesrc --group General --key rules "$(IFS=,; echo "${list[*]}")"
kwriteconfig6 --file kwinrulesrc --group General --key count "${#list[@]}"

qdbus-qt6 org.kde.KWin /KWin reconfigure

#!/usr/bin/env bash
# Login screen (SDDM): Breeze login theme over gruv.jpg, with the rice's colors.
# SDDM runs as its own user before anyone logs in, so it can't read files in your home folder;
# everything it needs is copied to system locations. Needs root; run it from a terminal:
#   sudo ~/dotfiles/scripts/sddm-apply.sh
# The first run backs up what it replaces to ~/rice-backup-2026-10-27/system/.
set -euo pipefail
[[ $EUID -eq 0 ]] || { echo "run with sudo: sudo $0" >&2; exit 1; }
user="${SUDO_USER:?run via sudo, not as root directly}"
home=$(getent passwd "$user" | cut -d: -f6)
dot="$home/dotfiles"
backup="$home/rice-backup-2026-10-27/system"
theme=/usr/share/sddm/themes/breeze
sddm_home=$(getent passwd sddm | cut -d: -f6) # /var/lib/sddm
kde_settings=/etc/sddm.conf.d/kde_settings.conf # the file System Settings' Login Screen page writes
synced=(kdeglobals plasmarc kcminputrc)          # what that page's "Apply Plasma Settings" copies

backup_once() { # backup_once <file>: keep the original the first time only
    [[ -e "$1" && ! -e "$backup$1" ]] || return 0
    install -D -m 644 "$1" "$backup$1"
    chown -R "$user:" "$home/rice-backup-2026-10-27/system"
}

# 1. The wallpaper, somewhere SDDM can read.
install -D -m 644 "$dot/wallpaper/.local/share/wallpapers/gruv.jpg" /usr/share/wallpapers/rice/gruv.jpg

# 2. Breeze login theme on that wallpaper. theme.conf.user overrides theme.conf and survives
#    package updates. color = what shows if the image can't load (Breeze's default is KDE blue).
backup_once "$theme/theme.conf.user"
cat >"$theme/theme.conf.user" <<'EOF'
[General]
type=image
background=/usr/share/wallpapers/rice/gruv.jpg
color=#1b1d22
EOF

# 3. Switch SDDM from Nordic-Plasma-6 to Breeze.
backup_once "$kde_settings"
kwriteconfig6 --file "$kde_settings" --group Theme --key Current breeze

# 4. Colors and cursor: Breeze's login screen reads KDE settings from the sddm user's home.
install -d -o sddm -g sddm "$sddm_home/.config"
for f in "${synced[@]}"; do
    backup_once "$sddm_home/.config/$f"
    [[ -f "$home/.config/$f" ]] && install -o sddm -g sddm -m 644 "$home/.config/$f" "$sddm_home/.config/$f"
done

echo "SDDM: theme=$(kreadconfig6 --file "$kde_settings" --group Theme --key Current), background=$(grep '^background=' "$theme/theme.conf.user" | cut -d= -f2)"
echo "Takes effect the next time the login screen shows (log out, or reboot)."

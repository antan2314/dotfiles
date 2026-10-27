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

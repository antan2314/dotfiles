# dotfiles

A dwm-style rice of KDE Plasma 6 (Wayland) on Fedora 44: Krohnkite tiling, a thin text top bar, and the Gruvbox Material palette with an orange `#f39a4b` accent.

Built against: Fedora 44, Plasma 6.7.5, KWin 6.7.5.

## How this repo works

Each top-level folder is a **Stow package**. Its contents copy the layout of `$HOME`. For example, `kitty/.config/kitty/kitty.conf` ends up at `~/.config/kitty/kitty.conf`. To link a package into place:

```sh
cd ~/dotfiles
stow kitty        # creates the symlinks
stow -D kitty     # removes them
```

Stow targets the parent directory by default (`~`), so these commands need no extra flags. `.stowrc` turns on `--no-folding`, so Stow links individual files and never whole folders. Without it, Stow could symlink a folder like `~/.local/share/color-schemes` into the repo, and anything KDE saved there later would end up inside the repo.

**The exception is KDE's own rc files** (`kwinrc`, `kdeglobals`, the panel config). KDE rewrites them every time you change a setting, and that rewrite replaces a symlink with a regular file. So instead of symlinking them, this repo keeps scripts that apply the settings with `kwriteconfig6` and Plasma's scripting API. `scripts/` is **not** a Stow package. Run its scripts directly:

```sh
cd ~/dotfiles
stow kde-colors wallpaper
./scripts/kde-apply.sh
```

## Components

| Component | Config in repo | Live location |
|---|---|---|
| JetBrains Mono Nerd Font v3.5.1 | (not in repo, from Nerd Fonts GitHub releases) | `~/.local/share/fonts/JetBrainsMonoNerdFont/` |
| Color scheme "Gruvbox Orange" | `kde-colors/.local/share/color-schemes/GruvboxOrange.colors` | symlinked; applied by `scripts/kde-apply.sh` |
| Plasma style "default" (Breeze, follows the color scheme) | `scripts/kde-apply.sh` | `~/.config/plasmarc` |
| Wallpaper | `wallpaper/.local/share/wallpapers/gruv.jpg` | symlinked; applied by `scripts/kde-apply.sh` |

## Rollback

Backups of the original configs are in `~/rice-backup-2026-10-27/`, which mirrors the layout of `$HOME`.

If the desktop breaks:

1. **Disable Krohnkite** (once it's installed):
   ```sh
   kwriteconfig6 --file kwinrc --group Plugins --key krohnkiteEnabled false
   qdbus-qt6 org.kde.KWin /KWin reconfigure
   ```
2. **Remove any Stow symlinks** that point into this repo (`stow -D <package>` for each package).
3. **Restore the backed-up files** over the current ones:
   ```sh
   cp -a ~/rice-backup-2026-10-27/. ~/
   ```
4. **Re-apply the old theme** so the running session picks it up (restored files alone don't always reload):
   ```sh
   plasma-apply-colorscheme nordicbluish
   plasma-apply-desktoptheme Nordic-darker-solid
   ```
5. **Restart the shell**:
   ```sh
   systemctl --user restart plasma-plasmashell.service
   ```
6. Log out and back in if KWin settings (borders, gaps) still look wrong.

If Plasma won't draw a desktop at all, switch to a text console with Ctrl+Alt+F3, log in, and run steps 1–3 there. Then reboot.

The old wallpaper (`Utterly-Nord`) is recorded in the backed-up `plasma-org.kde.plasma.desktop-appletsrc`, so step 3 plus the restart in step 5 brings it back.

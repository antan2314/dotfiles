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

### Setting it up from scratch

```sh
# 1. Packages (Fedora repos) and the font
sudo dnf install stow kitty fish btop cava playerctl          # fastfetch ships with Fedora KDE
sudo dnf install cbonsai asciiquarium astroterm cmatrix fzf gcc  # toys (gcc builds lavat)
cargo install --locked weathr rusty-rain                     # toys, from crates.io (needs rustup)
#    JetBrains Mono Nerd Font: unpack JetBrainsMono.tar.xz from the Nerd Fonts releases
#    into ~/.local/share/fonts/JetBrainsMonoNerdFont/, then: fc-cache -f

# 2. Link the config packages
cd ~/dotfiles
stow kde-colors wallpaper kde-decoration kitty fish btop cava fastfetch bin spicetify weathr

# 3. Things that are downloaded (each pinned to a version + sha256)
./scripts/install-krohnkite.sh
./scripts/install-panel-colorizer.sh
./scripts/install-pipes.sh
./scripts/install-lavat.sh         # builds the lava lamp for toys
./scripts/install-spicetify.sh
./scripts/install-widgets.sh       # the bar widgets in plasmoids/ (copied, see below)

# 4. KDE settings, the bar, the browsers
./scripts/kde-apply.sh             # colors, tiling, borders, desktops, all shortcuts, window rules
./scripts/bar.sh                   # replaces ALL panels; --keep-bottom keeps bottom ones
./scripts/link-browsers.sh         # then restart Zen and Firefox

# 5. Spotify (Flatpak). Open it once and log in, then:
sudo sh -c 'D=/var/lib/flatpak/app/com.spotify.Client/x86_64/stable/active/files/extra/share/spotify; chmod a+wr "$D" && chmod -R a+wr "$D/Apps"'
./scripts/spicetify-apply.sh

# 6. Login screen (runs as root; SDDM can't read your home folder, so it copies what it needs)
sudo ./scripts/sddm-apply.sh
```

Every script is safe to re-run.

**Plasma widgets are a second exception.** Plasma refuses widget files that are symlinks pointing outside the widget's folder ("Path traversal attempt detected"). So the bar widgets in `plasmoids/` are installed as copies by `scripts/install-widgets.sh`. After editing one, re-run that script and then `scripts/bar.sh`.

## Components

| Component | Config in repo | Live location |
|---|---|---|
| JetBrains Mono Nerd Font v3.5.1 | (not in repo, from Nerd Fonts GitHub releases) | `~/.local/share/fonts/JetBrainsMonoNerdFont/` |
| Color scheme "Gruvbox Orange" | `kde-colors/.local/share/color-schemes/GruvboxOrange.colors` | symlinked; applied by `scripts/kde-apply.sh` |
| Plasma style "default" (Breeze, follows the color scheme) | `scripts/kde-apply.sh` | `~/.config/plasmarc` |
| Wallpaper | `wallpaper/.local/share/wallpapers/gruv.jpg` | symlinked; applied by `scripts/kde-apply.sh` |
| Lock screen wallpaper (gruv.jpg) | `scripts/kde-apply.sh` | `~/.config/kscreenlockerrc` |
| Splash screen: none | `scripts/kde-apply.sh` | `~/.config/ksplashrc` |
| No "Switch User" (it freezes the display with auto-login, see Keybindings) | `scripts/kde-apply.sh` | `~/.config/kdeglobals` `[KDE Action Restrictions]` |
| Login screen (SDDM): Breeze theme over gruv.jpg, rice colors | `scripts/sddm-apply.sh` (**sudo**) | `/etc/sddm.conf.d/kde_settings.conf`, `/usr/share/sddm/themes/breeze/theme.conf.user`, `/usr/share/wallpapers/rice/gruv.jpg`, `/var/lib/sddm/.config/` |
| Krohnkite 0.9.10.0 (tiling) | `scripts/install-krohnkite.sh` (pinned + sha256), settings in `scripts/kde-apply.sh` | `~/.local/share/kwin/scripts/krohnkite/`, `[Script-krohnkite]` in `~/.config/kwinrc` |
| Global shortcut changes | `scripts/kde-apply.sh` (`set_keys`) | held by KWin, saved to `~/.config/kglobalshortcutsrc` |
| Window borders: Aurorae theme "GruvboxOrange" (2px, no title bar) | `kde-decoration/.local/share/aurorae/themes/GruvboxOrange/` | symlinked; selected in `[org.kde.kdecoration2]` of `~/.config/kwinrc` by `scripts/kde-apply.sh` |

| Top bar (24px, both screens, tray on the main one) | `scripts/bar.js`, run by `scripts/bar.sh` | panels in `~/.config/plasma-org.kde.plasma.desktop-appletsrc` |
| Bar widget "dwm tags" (desktops as icons + window title) | `plasmoids/org.dotfiles.dwmtags/` | copied to `~/.local/share/plasma/plasmoids/` |
| Bar widget "dwm status" (cpu, vol, mem, clock, now playing) | `plasmoids/org.dotfiles.dwmstatus/` | copied to `~/.local/share/plasma/plasmoids/`; needs `playerctl` (Fedora repo) |
| Panel Colorizer 8.0.0 (flat `#16181c` bar) | `scripts/install-panel-colorizer.sh` (pinned + sha256), settings in `scripts/bar.js` | `~/.local/share/plasma/plasmoids/luisbocanegra.panel.colorizer/` |
| 4 desktops: term, web, chat, music; **each screen switches on its own** (`[Windows] PerOutputVirtualDesktops`) | `scripts/kde-apply.sh` | KWin (`[Desktops]`, `[Windows]` in `~/.config/kwinrc`) |
| kitty (terminal; default in KDE) | `kitty/.config/kitty/kitty.conf` | symlinked |
| fish (only inside kitty; login shell stays bash) | `fish/.config/fish/config.fish`, `functions/fish_prompt.fish` | symlinked; fish keeps its own `fish_variables` next to them |
| btop theme + settings | `btop/.config/btop/themes/gruvbox-orange.theme`, `btop.conf` | symlinked; btop writes setting changes from its menu through the link into the repo |
| cava | `cava/.config/cava/config` | symlinked |
| fastfetch | `fastfetch/.config/fastfetch/config.jsonc` | symlinked |
| pipes.sh (pinned commit + sha256) | `scripts/install-pipes.sh`; palette flags in `bin/.local/bin/pipes` | `~/.local/bin/pipes.sh`, `~/.local/bin/pipes` (symlinked) |
| Zen theme (Twilight 1.24t) | `browsers/zen/userChrome.css`, `browsers/zen/user.js` | symlinked into the Zen profile by `scripts/link-browsers.sh` |
| Firefox theme (158) | `browsers/firefox/userChrome.css`, `browsers/firefox/user.js` | symlinked into the Firefox profile by `scripts/link-browsers.sh` |
| Desktop keys Meta+1–4 / Meta+Shift+1–4 | `scripts/kde-apply.sh` (Phase 7) | KWin shortcuts |
| Window rules: browsers → web, Discord → chat, Spotify → music, monitor-* and codewall → term | `scripts/kde-apply.sh` (`rule`) | `~/.config/kwinrulesrc` (groups `rice-*`) |
| `codewall`: your repos' code typing itself out, on "term" at login | `bin/.local/bin/codewall`, repo list `codewall/.config/codewall/repos`, autostart `codewall/.config/autostart/codewall.desktop`, `scripts/codewall-sync.sh` | symlinked; gh: repos cloned code-only into `~/.cache/codewall` |
| `monitor` (btop + cava + pipes on the **right screen** of term), also at login | `bin/.local/bin/monitor`, `bin/.local/bin/kwin-send-to-output`, `autostart/.config/autostart/monitor.desktop`, `bin/.local/share/applications/monitor.desktop` | symlinked; "Monitor" in KRunner |
| `toys`: a menu of terminal eye candy (bonsai, aquarium, lava lamp, night sky, weather, matrix, rain, pipes, GIFs), in the palette | `bin/.local/bin/toys`, `bin/.local/share/applications/toys.desktop` | symlinked; "Toys" in KRunner; tools from dnf, cargo and `scripts/install-lavat.sh` (pinned + sha256) |
| `gifloop`: a looping GIF filling the kitty window (kitty only) | `bin/.local/bin/gifloop` | symlinked; GIFs go in `~/Pictures/terminal-gifs/` (not in repo) |
| weathr: home location and units for the weather and night-sky toys | `weathr/.config/weathr/config.toml` | symlinked |
| Spotify theme "GruvboxOrange" (spicetify 2.46.4, **Flatpak** Spotify) | `spicetify/.config/spicetify/Themes/GruvboxOrange/`, `scripts/install-spicetify.sh`, `scripts/spicetify-apply.sh` | theme symlinked; spicetify patches the Flatpak's Spotify files |

Fedora packages for Phase 5: `sudo dnf install kitty fish btop cava playerctl`. Then `stow kitty fish btop cava fastfetch bin`.

Notes:
- **kitty keeps window decorations on.** Our KWin decoration has no title bar, and it's what draws the orange focus border.
- **kitty maps color 208 to the orange accent.** Color 208 is xterm's "dark orange", so tools that ask for it (pipes.sh) get `#f39a4b`.
- **cava uses `method = pulse`.** Fedora builds cava without native PipeWire input, and PipeWire's Pulse layer serves the same audio.
- **btop has `vim_keys` on:** h/j/k/l move around, matching the tiling keys.
- **The weather and night-sky toys use the coordinates in `weathr/.config/weathr/config.toml`**, set by hand (`auto = false`): IP auto-detect would find the NordVPN server, not home. On another machine or town, change them there; `toys` reads astroterm's location from the same file.

### Browsers and apps (Phase 6)

- **userChrome.css uses variables, not selectors**, because both browsers rename things between versions. Zen's names come from its own `zen-theme.css`. Firefox 158 renamed its theme variables (`--toolbar-bgcolor` became `--toolbar-background-color` and so on), and the ones used here were checked against its `omni.ja`. If a browser update makes a part of the UI lose its colors, that's the first place to look.
- **user.js** is reapplied at every browser start. To change one of its prefs for good, edit it here, not in `about:config`.
- **Spotify:** the Snap version can't be themed (read-only image), so this uses the Flatpak. **After a Spotify Flatpak update** the files are root-owned and unthemed again. Run this in a terminal, then `./scripts/spicetify-apply.sh`:
  ```sh
  sudo sh -c 'D=/var/lib/flatpak/app/com.spotify.Client/x86_64/stable/active/files/extra/share/spotify; chmod a+wr "$D" && chmod -R a+wr "$D/Apps"'
  ```
- **New tab page:** the Bonjourr extension (installed by hand), with `gruv.jpg` as its background and its search bar on.
- **Discord is not themed.** The options (Vencord, Vesktop) are client mods, which break Discord's Terms of Service.

The tray shows only notifications and network. Everything else is behind its `^` arrow; the list is `trayHidden` in `scripts/bar.js`. A new app's tray icon shows until its id is added there.

With no title bar: **Meta+drag** moves a floating window, **Meta+right-drag** resizes it. Maximized and monocle windows have no frame.

Krohnkite moved from GitHub (`anametologin/krohnkite`, archived Dec 2025) to [Codeberg](https://codeberg.org/anametologin/Krohnkite).

## Keybindings

Krohnkite (dwm-style). Layouts: tile (default), monocle, floating.

| Keys | Action |
|---|---|
| Meta+J / Meta+K | focus down / up (next / previous in the stack) |
| Meta+H / Meta+L | focus left / right |
| Meta+Shift+J/K/H/L or Meta+Arrows | move the window down / up / left / right (crosses to the other screen at the edge) |
| Meta+Ctrl+H/L | shrink / grow width (master area) |
| Meta+Ctrl+J/K | grow / shrink height |
| Meta+Return | make the focused window the master |
| Meta+I / Meta+D | more / fewer windows in the master area |
| Meta+T / Meta+M | tile layout / monocle layout |
| Meta+\\ / Meta+\| | next / previous layout |
| Meta+F | toggle float for this window |
| Meta+R | rotate the layout |

KDE shortcuts moved to make room:

| Action | Was | Now |
|---|---|---|
| Lock screen | Meta+L | Meta+Esc (and the Screensaver key) |
| Peek at desktop | Meta+D | Meta+Shift+D |
| KWin Tiles Editor | Meta+T | unbound (fights Krohnkite) |
| KWin Quick Tile left/right/up/down | Meta+Arrows | unbound (KWin moved the window, Krohnkite snapped it back) |

Meta+Shift+Left/Right (move window to the previous/next screen) are unchanged.

Desktops (dwm tags): 1 term, 2 web, 3 chat, 4 music. **Each screen has its own current desktop**, like dwm's per-monitor tags. Meta+N switches the screen that has focus, so the right screen can stay on term (the monitor tiles) while the left goes to web. Desktop 1 is split: terminals and codewall on the left screen, monitor tiles on the right.

| Keys | Action |
|---|---|
| Meta+1…4 (or Ctrl+F1…F4) | go to desktop 1…4 on the focused screen |
| Meta+Shift+1…4 | send the focused window to desktop 1…4 |
| Meta+Shift+Left/Right | send the focused window to the other screen |

| Bar / launcher | Action |
|---|---|
| tap Meta, type `monitor` | open the monitor tiles on the right screen (also runs at login) |
| tap Meta, type `codewall` | reopen the codewall tile (it also starts at login, on term) |
| tap Meta, type `toys` (or `toys` in kitty) | the toys menu: Enter runs one, `q` back to the menu, Esc closes. `toys bonsai`, `toys random` skip the menu |
| Ctrl+Alt+Del (or tap Meta, type `log out`) | log out, restart or shut down. The bar has no app menu, and the lock screen only offers Sleep |

**Screens by name:** KWin's window rules can only target a screen by its position, and that shifts if the TV on HDMI-A-1 is plugged in. So `monitor` uses `kwin-send-to-output DP-2 <classes>...`, which loads a one-shot KWin script that moves the windows to the screen *named* DP-2. The script loads from a fresh folder as `main.qml`, because KWin caches scripts by path and Qt rejects hyphenated QML file names.

**Autostart needs full paths:** Plasma starts login apps through systemd, which checks each entry's `Exec` program against its own PATH. That PATH lacks `~/.local/bin`, so a bare `Exec=monitor` is skipped with "Exec binary 'monitor' does not exist" (see `journalctl --user -b | grep autostart`). `monitor.desktop` runs `sh -c "exec ~/.local/bin/monitor"`, and `sh` expands the `~`. Desktop files don't expand `~` or `$HOME` themselves, and a `\$HOME` escape reaches `sh` still escaped. Codewall's entry is fine because it starts with `kitty`, which is in `/usr/bin`.

**codewall:**
- **Which repos:** edit `~/.config/codewall/repos`. Each line is a local path, or `gh:owner/repo` followed by `./scripts/codewall-sync.sh`.
- **How it picks:** a repo first, then a file in it, so a big repo like tailscale doesn't crowd out the small ones.
- **Colors:** `bat --theme=ansi` highlights with the terminal's 16 colors, so the palette carries over.
- **Speed and chunk size:** `CHARS_PER_SEC` and `MAX_LINES` at the top of the script.
| Meta+Shift+Return or Ctrl+Alt+T | open kitty (Konsole no longer has Ctrl+Alt+T) |
| tap Meta (or Alt+Space, Alt+F2) | KRunner: type an app name, Enter (dwm's dmenu). In Plasma 6.7 a Meta tap is a normal global shortcut (on KRunner's `_launch`), not kwinrc's old `[ModifierOnlyShortcuts]` |
| click a tag icon | switch to that desktop |
| scroll / click on `vol` | change volume / mute |
| click / right-click the song | play-pause / next |

## Rollback

Backups of the original configs are in `~/rice-backup-2026-10-27/`, which mirrors the layout of `$HOME`.

If the desktop breaks:

1. **Disable Krohnkite** (once it's installed):
   ```sh
   kwriteconfig6 --file kwinrc --group Plugins --key krohnkiteEnabled false
   qdbus-qt6 org.kde.KWin /KWin reconfigure
   ```
   To restore the KDE shortcuts that Phase 2 moved (copying back the `kglobalshortcutsrc` file isn't enough, because KWin holds shortcuts in memory and overwrites the file):
   ```sh
   k='busctl --user call org.kde.kglobalaccel /kglobalaccel org.kde.KGlobalAccel setForeignShortcutKeys asa(ai) 4'
   # Unbind Krohnkite's copies first so the keys are free
   $k kwin KrohnkiteFocusRight "" "" 0
   $k kwin KrohnkiteDecrease "" "" 0
   $k kwin KrohnkiteTileLayout "" "" 0
   for a in Left Right Up Down; do $k kwin KrohnkiteShift$a "" "" 0; done
   # Put the originals back
   $k ksmserver "Lock Session" "" "" 2 4 268435532 0 0 0 4 16777402 0 0 0   # Meta+L, Screensaver
   $k kwin "Show Desktop" "" "" 1 4 268435524 0 0 0                        # Meta+D
   $k kwin "Edit Tiles" "" "" 1 4 268435540 0 0 0                          # Meta+T
   $k kwin "Window Quick Tile Left" "" "" 1 4 285212690 0 0 0              # Meta+Left
   $k kwin "Window Quick Tile Right" "" "" 1 4 285212692 0 0 0             # Meta+Right
   $k kwin "Window Quick Tile Top" "" "" 1 4 285212691 0 0 0               # Meta+Up
   $k kwin "Window Quick Tile Bottom" "" "" 1 4 285212693 0 0 0            # Meta+Down
   $k kitty.desktop _launch "" "" 0
   $k org.kde.konsole.desktop _launch "" "" 1 4 201326676 0 0 0            # Ctrl+Alt+T back to Konsole
   # Desktop keys: Meta+1..5 back to the (old) task manager; switching keeps only Ctrl+F1..F4
   for n in 1 2 3 4 5; do
     $k kwin "Window to Desktop $n" "" "" 0
     $k plasmashell "activate task manager entry $n" "" "" 1 4 $((0x10000030 + n)) 0 0 0
   done
   for n in 1 2 3 4; do $k kwin "Switch to Desktop $n" "" "" 1 4 $((0x05000030 + n - 1)) 0 0 0; done
   $k kwin "Switch to Desktop 5" "" "" 0
   # Meta tap back to the app launcher; KRunner keeps Alt+Space, Alt+F2, Search
   $k org.kde.krunner.desktop _launch "" "" 3 4 134217760 0 0 0 4 150994993 0 0 0 4 16777362 0 0 0
   $k plasmashell "activate application launcher" "" "" 2 4 16777250 0 0 0 4 150994992 0 0 0   # Meta, Alt+F1
   ```
   Restoring `kdeglobals` in step 3 puts Konsole back as the default terminal.
2. **Remove any Stow symlinks** that point into this repo (`stow -D <package>` for each package).
3. **Restore the backed-up files** over the current ones. Stop Plasma first, or it may save its current panels over the restored layout when it quits:
   ```sh
   systemctl --user stop plasma-plasmashell.service
   cp -a ~/rice-backup-2026-10-27/. ~/
   systemctl --user start plasma-plasmashell.service
   ```
   That brings back the old panels. The bar widgets and Panel Colorizer stay installed but unused. Remove them with `kpackagetool6 -t Plasma/Applet -r <id>` if you like.
4. **Re-apply the old theme** so the running session picks it up (restored files alone don't always reload):
   ```sh
   plasma-apply-colorscheme nordicbluish
   plasma-apply-desktoptheme Nordic-darker-solid
   # Window decoration: drop our overrides so the Nordic defaults in ~/.config/kdedefaults/kwinrc apply again
   for key in theme BorderSize BorderSizeAuto; do kwriteconfig6 --file kwinrc --group org.kde.kdecoration2 --key $key --delete; done
   qdbus-qt6 org.kde.KWin /KWin reconfigure
   ```
5. Log out and back in if KWin settings (borders, gaps, desktops) still look wrong.

If Plasma won't draw a desktop at all, switch to a text console with Ctrl+Alt+F3, log in, and run steps 1–3 there. Then reboot.

The old wallpaper (`Utterly-Nord`) is recorded in the backed-up `plasma-org.kde.plasma.desktop-appletsrc`, so step 3 brings it back.

**Login screen (SDDM):** `sddm-apply.sh` saved the originals it replaced in `~/rice-backup-2026-10-27/system/`, laid out from `/`. To go back to Nordic:
```sh
sudo kwriteconfig6 --file /etc/sddm.conf.d/kde_settings.conf --group Theme --key Current Nordic-Plasma-6
sudo rm -f /usr/share/sddm/themes/breeze/theme.conf.user   # didn't exist before
```

**Browsers and Spotify:**
- Delete the `user.js` and `chrome/userChrome.css` symlinks in each browser profile. Prefs that `user.js` already set stay in `prefs.js`, so also reset them in `about:config`: `toolkit.legacyUserProfileCustomizations.stylesheets`, plus `zen.theme.*` in Zen.
- `spicetify restore` puts Spotify's original files back.

## License

MIT, see [LICENSE](LICENSE). The configs come as is, with no warranty: back up your own setup before using them.

Not covered: the wallpaper `wallpaper/.local/share/wallpapers/gruv.jpg` belongs to its creator and is here only for my own setup. The tools the `scripts/` folder downloads (pipes.sh, lavat and others) keep their own licenses.

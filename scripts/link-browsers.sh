#!/usr/bin/env bash
# Symlinks userChrome.css and user.js into the Zen and Firefox profiles each browser actually uses.
# Not a Stow package: profile folder names are random per machine (and Zen's has spaces).
# Restart the browser afterwards; both files are only read at startup.
set -euo pipefail
dot="$(cd "$(dirname "$0")/.." && pwd)"

# installs.ini maps each installed copy to its profile: [<install hash>] Default=<folder>
profile_dir() {
    local root="$1"
    local rel
    rel="$(awk -F= '$1=="Default" {print $2; exit}' "$root/installs.ini")"
    [[ -n "$rel" ]] || { echo "no Default= in $root/installs.ini" >&2; return 1; }
    echo "$root/$rel"
}

link() { # link <browser> <profile dir>
    local src="$dot/browsers/$1" dir="$2"
    [[ -d "$dir" ]] || { echo "skip $1: no profile at $dir"; return; }
    mkdir -p "$dir/chrome"
    ln -sfn "$src/userChrome.css" "$dir/chrome/userChrome.css"
    ln -sfn "$src/user.js" "$dir/user.js"
    echo "$1 -> $dir"
}

link zen "$(profile_dir "$HOME/.config/zen")"
link firefox "$(profile_dir "$HOME/.mozilla/firefox")"

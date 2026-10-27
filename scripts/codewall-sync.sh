#!/usr/bin/env bash
# Clones (or refreshes) the gh:<owner>/<repo> entries of ~/.config/codewall/repos into
# ~/.cache/codewall. Only the latest commit, and only code files are downloaded:
# --filter=blob:none skips file contents up front, and the sparse checkout then fetches just
# the files matching the patterns. That keeps big repos small (artcraft is 1.3 GB in full).
set -euo pipefail

conf="$HOME/.config/codewall/repos"
cache="$HOME/.cache/codewall"
# Keep in sync with CODE in bin/.local/bin/codewall.
patterns=('*.py' '*.go' '*.rs' '*.java' '*.cs' '*.js' '*.ts' '*.tsx' '*.jsx' '*.html' '*.css'
          '*.c' '*.h' '*.cpp' '*.hpp' '*.kt' '*.lua' '*.sh' '*.qml' '*.swift')
mkdir -p "$cache"

grep -o '^gh:[^[:space:]#]*' "$conf" | cut -d: -f2 | while read -r slug; do
    dir="$cache/${slug##*/}"
    if [[ -d "$dir/.git" ]]; then
        git -C "$dir" pull --quiet --depth 1 && echo "refreshed $slug" || echo "couldn't refresh $slug (offline?)"
        continue
    fi
    git clone --quiet --depth 1 --filter=blob:none --no-checkout "https://github.com/$slug.git" "$dir"
    git -C "$dir" sparse-checkout set --no-cone "${patterns[@]}"
    git -C "$dir" checkout --quiet
    echo "cloned $slug ($(du -sh "$dir" | cut -f1))"
done

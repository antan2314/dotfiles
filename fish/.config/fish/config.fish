# fish runs only inside kitty (kitty.conf: `shell fish`); the login shell is still bash.

if status is-interactive
    set -g fish_greeting # no welcome message

    # Syntax highlighting in the palette. `set -g` (global) beats fish's universal defaults
    # stored in fish_variables, so this file stays the single source of truth.
    set -g fish_color_normal d4be98
    set -g fish_color_command a9b665
    set -g fish_color_keyword f39a4b
    set -g fish_color_param d4be98
    set -g fish_color_option 89b482
    set -g fish_color_quote d8a657
    set -g fish_color_redirection 7daea3
    set -g fish_color_end 7daea3
    set -g fish_color_operator 89b482
    set -g fish_color_escape d3869b
    set -g fish_color_error ea6962
    set -g fish_color_comment 7c6f64
    set -g fish_color_autosuggestion 7c6f64
    set -g fish_color_valid_path --underline
    set -g fish_color_selection --background=3a3d44
    set -g fish_color_search_match --background=3a3d44
    set -g fish_color_cancel ea6962

    set -g fish_pager_color_prefix f39a4b
    set -g fish_pager_color_completion d4be98
    set -g fish_pager_color_description 7c6f64
    set -g fish_pager_color_progress 7c6f64
    set -g fish_pager_color_selected_background --background=3a3d44
end

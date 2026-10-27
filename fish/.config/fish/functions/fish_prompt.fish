# Minimal prompt:  ~/dotfiles main ❯
# directory in aqua, git branch muted, arrow orange (red if the last command failed).
function fish_prompt
    set -l last_status $status
    set -l arrow_color f39a4b
    if test $last_status -ne 0
        set arrow_color ea6962
    end

    echo -n (set_color 89b482)(prompt_pwd)
    echo -n (set_color 7c6f64)(fish_vcs_prompt ' %s')
    echo -n (set_color $arrow_color)' ❯ '(set_color normal)
end

# fish. Colors come from the active rice (rices/<name>/rice.fish).
fish_add_path -gP ~/bin ~/.local/bin
status is-interactive; or exit

set -g fish_greeting

alias ls 'eza --icons=auto --group-directories-first'
alias ll 'eza -lah --icons=auto --git --group-directories-first'
alias tree 'eza --tree --icons=auto'
alias grep 'grep --color=auto'
alias cat 'bat --paging=never --style=plain'

set -gx BAT_THEME ansi
set -gx MANPAGER 'bat -plman'
set -gx MANROFFOPT -c

# yazi, staying in the folder you quit from
function y
    set -l tmp (mktemp -t yazi-cwd.XXXXXX)
    command yazi $argv --cwd-file=$tmp
    set -l cwd (command cat -- $tmp)
    test -n "$cwd" -a "$cwd" != "$PWD" -a -d "$cwd"; and builtin cd -- $cwd
    command rm -f -- $tmp
end

set -l rice (command cat ~/.config/rices/.current 2>/dev/null)
test -r ~/.config/rices/$rice/rice.fish; and source ~/.config/rices/$rice/rice.fish

fzf --fish | source
zoxide init fish | source
starship init fish | source
# Prompts you have already used shrink to the mark, as in zsh
function starship_transient_prompt_func
    starship module character
end
enable_transience


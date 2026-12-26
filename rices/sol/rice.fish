# Sol: what you typed is light, what it acts on is grey, amber is only the cursor's place
set -g fish_color_normal d6d6d6
set -g fish_color_command a8b08a
set -g fish_color_keyword 8ea4bd
set -g fish_color_param d6d6d6
set -g fish_color_option c4c4c4
set -g fish_color_quote d9b27c
set -g fish_color_redirection 8fb3b0
set -g fish_color_end 8fb3b0
set -g fish_color_operator 8fb3b0
set -g fish_color_escape b99fb6
set -g fish_color_error f59a8c
set -g fish_color_comment 858585
set -g fish_color_autosuggestion 858585
set -g fish_color_valid_path --underline
set -g fish_color_selection --background=3a3a3a
set -g fish_color_search_match --background=3a3a3a
set -g fish_color_cancel f59a8c
set -g fish_pager_color_prefix f2b04b
set -g fish_pager_color_completion d6d6d6
set -g fish_pager_color_description 939393
set -g fish_pager_color_progress 939393
set -g fish_pager_color_selected_background --background=2b2b2b

set -gx FZF_DEFAULT_OPTS "--no-unicode --height=40% --layout=reverse --info=inline-right --no-separator --no-scrollbar \
--color=fg:#c4c4c4,fg+:#f2b04b,bg+:#2b2b2b,hl:#8ea4bd,hl+:#f2b04b \
--color=prompt:#f2b04b,pointer:#f2b04b,marker:#a8b08a,info:#939393"

# Characters only: no icon font, and trees drawn with |-- instead of line glyphs
alias ls 'eza --icons=never --group-directories-first'
alias ll 'eza -lah --icons=never --git --group-directories-first'
function tree
    eza --tree --icons=never --color=always $argv | string replace -a '├──' '|--' | string replace -a '└──' '`--' | string replace -a '│' '|'
end

if set -q KITTY_WINDOW_ID
    function fastfetch
        command fastfetch --logo-type kitty-icat --logo ~/.config/rices/sol/assets/arch-spin.gif --logo-width 32 --logo-height 15 $argv
    end
end

# Sol overrides for the colors set in .zshrc
export FZF_DEFAULT_OPTS="--no-unicode --height=40% --layout=reverse --info=inline-right --no-separator --no-scrollbar \
--color=fg:#c4c4c4,fg+:#181818,bg+:#f2b04b,hl:#e5786a,hl+:#181818 \
--color=prompt:#f2b04b,pointer:#181818,marker:#a8b08a,info:#939393"
_transient_finish() { PROMPT='%F{#f2b04b}>%f ' RPROMPT=''; zle reset-prompt }
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#858585'
ZSH_HIGHLIGHT_STYLES[command]='fg=#a8b08a'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#a8b08a'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#8ea4bd'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#d9b27c,underline'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#f59a8c'
ZSH_HIGHLIGHT_STYLES[path]='fg=#c9b48f,underline'
if [[ -n $KITTY_WINDOW_ID ]]; then
  fastfetch() {
    command fastfetch --logo-type kitty-icat --logo ~/.config/rices/sol/assets/arch-spin.gif --logo-width 32 --logo-height 15 "$@"
  }
fi

# Lantern overrides for the colors set in .zshrc
export FZF_DEFAULT_OPTS="--height=40% --layout=reverse --info=inline-right --no-separator --no-scrollbar \
--color=fg:#d3bfaf,fg+:#131a18,bg+:#f07a3c,hl:#ee7867,hl+:#131a18 \
--color=prompt:#f07a3c,pointer:#131a18,marker:#b0ae6c,info:#a3958c"
_transient_finish() { PROMPT='%F{#f07a3c}>%f ' RPROMPT=''; zle reset-prompt }
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#8f847d'
ZSH_HIGHLIGHT_STYLES[command]='fg=#b0ae6c'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#b0ae6c'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#8f9ccb'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#e8b06a,underline'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ff917f'
ZSH_HIGHLIGHT_STYLES[path]='fg=#fbad8b,underline'
if [[ -n $KITTY_WINDOW_ID ]]; then
  fastfetch() {
    command fastfetch --logo-type kitty-icat --logo ~/.config/rices/lantern/assets/arch-spin.gif --logo-width 30 --logo-height 15 "$@"
  }
fi

# Kronii overrides for the colors set in .zshrc
export FZF_DEFAULT_OPTS="--height=40% --layout=reverse --info=inline-right --no-separator --no-scrollbar \
--color=fg:#c9c6c0,fg+:#33ccff,bg+:#1a2038,hl:#d8ab62,hl+:#f0c983 \
--color=prompt:#d8ab62,pointer:#33ccff,marker:#d8ab62,info:#9a9db5"
_transient_finish() { PROMPT='%F{#33ccff}❯%f ' RPROMPT=''; zle reset-prompt }
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#7c82a3'
ZSH_HIGHLIGHT_STYLES[command]='fg=#33ccff'
ZSH_HIGHLIGHT_STYLES[alias]='fg=#33ccff'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=#6ea4f0'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=#d8ab62,underline'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=#ff90a4'
ZSH_HIGHLIGHT_STYLES[path]='fg=#f0c983,underline'

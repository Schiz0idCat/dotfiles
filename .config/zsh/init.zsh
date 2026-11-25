# Fallbacks for login shells, where Home Manager does not load hm-session-vars.
: "${XDG_CONFIG_HOME:=$HOME/.config}"
: "${XDG_CACHE_HOME:=$HOME/.cache}"
: "${XDG_DATA_HOME:=$HOME/.local/share}"
: "${XDG_STATE_HOME:=$HOME/.local/state}"
export XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_STATE_HOME

# Blank line between the last command and the prompt
function preexec() {
  __last_command="$1"
  __command_ran=1
}

function precmd() {
  if [[ $__command_ran == 1 && $__last_command != clear && $__last_command != reset ]]; then
    print
  fi
  unset __command_ran
  unset __last_command
}

zstyle ':completion:*' matcher-list 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'lsd --color=always $realpath'

[ -d "${XDG_STATE_HOME}/zsh" ] || mkdir -p "${XDG_STATE_HOME}/zsh"
bindkey '^k' history-search-backward
bindkey '^j' history-search-forward

source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/aliases.zsh"

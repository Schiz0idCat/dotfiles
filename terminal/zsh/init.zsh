# Línea en blanco entre el último comando y el prompt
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

[ -d "$XDG_STATE_HOME/zsh" ] || mkdir -p "$XDG_STATE_HOME/zsh"
bindkey '^k' history-search-backward
bindkey '^j' history-search-forward

source "${XDG_CONFIG_HOME:-$HOME/.config}/zsh/aliases.zsh"

# Resolve relative to this file, including when the clone path contains spaces.
typeset -g _mac_dotfiles=${${(%):-%x}:A:h:h}
source "$_mac_dotfiles/zsh/profile.zsh"

# Reuse the existing SSH agent. Never load keys or request a password at startup.
if [[ -d ~/.zsh/pure ]]; then fpath+=("$HOME/.zsh/pure"); fi
autoload -Uz compinit promptinit
compinit
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}' 'r:|?=**'
zstyle ':completion:*:cd:*' tag-order local-directories path-directories

promptinit
if (( ${prompt_themes[(I)pure]} )); then
  PURE_CMD_MAX_EXEC_TIME=10
  zstyle ':prompt:pure:user' show yes
  zstyle ':prompt:pure:host' show yes
  zstyle ':prompt:pure:user' color white
  zstyle ':prompt:pure:host' color white
  zstyle ':prompt:pure:path' color blue
  zstyle ':prompt:pure:git:branch' color yellow
  zstyle ':prompt:pure:prompt:*' color cyan
  zstyle ':prompt:pure:git:stash' show yes
  prompt pure
else
  PROMPT='%n@%m %1~ %# '
fi

source "$_mac_dotfiles/zsh/aliases.zsh"
if [[ -r ~/.zshrc.local ]]; then source ~/.zshrc.local; fi

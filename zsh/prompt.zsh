# Pure and its async worker are included in the checkout.
fpath=("$_mac_dotfiles/vendor/pure" "${fpath[@]}")
autoload -Uz promptinit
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

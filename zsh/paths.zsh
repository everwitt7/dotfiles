# Zsh keeps the first occurrence of each directory, including project paths.
typeset -gU path fpath
# Older shells may pass on a literal tilde in this entry.
path=("${(@)path:#\~/.local/bin}")

# Homebrew can be installed in either prefix on a Mac.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv zsh)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv zsh)"
fi

if [[ -n $HOMEBREW_PREFIX ]]; then
  for _dir in "$HOMEBREW_PREFIX"/opt/{openjdk,libpq}/bin; do
    [[ -d $_dir ]] && path=("$_dir" "${path[@]}")
  done
  fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" "${fpath[@]}")
fi
path=("$HOME/bin" "$HOME/.local/bin" "${path[@]}")
for _dir in "$HOME/.docker/bin" /Applications/Obsidian.app/Contents/MacOS; do
  [[ -d $_dir ]] && path+=("$_dir")
done
unset _dir
export PATH

# Shared project directories can go here. Keep machine-specific ones in this file.
if [[ -r ~/.config/zsh/projects.zsh ]]; then source ~/.config/zsh/projects.zsh; fi

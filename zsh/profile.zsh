# Login shells and interactive non-login shells both need these paths.
# This flag is deliberately shell-local so a child shell gets its own setup.
if (( ${+_mac_profile_loaded} )); then return 0; fi
typeset -g _mac_profile_loaded=1
typeset -gU path fpath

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

# Only source project loaders explicitly selected on this machine.
if [[ -r ~/.zprofile.local ]]; then source ~/.zprofile.local; fi

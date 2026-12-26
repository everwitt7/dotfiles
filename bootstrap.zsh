#!/bin/zsh -f
# Run from a clone or download this file on a new Mac.
emulate -LR zsh
setopt errexit nounset pipefail

die() { print -u2 -r -- "$*"; exit 1; }
confirm() {
  local reply
  [[ -t 0 ]] || die 'Run setup in an interactive terminal.'
  read -r "reply?$1 [y/N] "
  [[ $reply == [yY] ]] || die 'Stopped. Rerun this script to resume.'
}

check=0
typeset -a install_flags=()
for flag in "$@"; do
  case $flag in
    --check) check=1 ;;
    --all) install_flags=(--all) ;;
    *) die 'Usage: /bin/zsh -f bootstrap.zsh [--check] [--all]' ;;
  esac
done

[[ $OSTYPE == darwin* && $EUID != 0 && $HOME == /* && $HOME != / ]] ||
  die 'Run as your regular macOS account, without sudo.'
repo="$HOME/dotfiles"
url=https://github.com/everwitt7/dotfiles.git
if [[ -e $repo || -L $repo ]]; then
  [[ ! -L $repo && -d $repo/.git ]] || die 'Existing ~/dotfiles is not a regular clone. Left untouched.'
elif (( check )); then
  die 'Missing ~/dotfiles. Run bootstrap without --check first.'
fi

if ! /usr/bin/xcode-select -p >/dev/null 2>&1 || ! /usr/bin/xcrun --find git >/dev/null 2>&1; then
  (( !check )) || die 'Missing Apple Command Line Tools.'
  confirm 'Request Apple Command Line Tools?'
  /usr/bin/xcode-select --install
  print 'Finish the Apple installer and rerun this script.'
  exit 1
fi

umask 077
export GIT_TERMINAL_PROMPT=0
if [[ ! -d $repo ]]; then
  git -c credential.helper= clone "$url" "$repo"
fi

# Existing SSH clones can keep their push setup. Always verify over public HTTPS.
origin=$(git -C "$repo" config --get remote.origin.url) || die 'Missing origin in ~/dotfiles.'
case $origin in
  "$url"|git@github.com:everwitt7/dotfiles.git) ;;
  *) die 'Unexpected origin in ~/dotfiles. Left untouched.' ;;
esac
pending=$(git -C "$repo" status --porcelain)
[[ -z $pending ]] || die 'Review pending changes in ~/dotfiles first.'
remote=$(git -C "$repo" -c credential.helper= ls-remote --exit-code "$url" refs/heads/main)
head=$(git -C "$repo" rev-parse HEAD)
[[ ${remote%%[[:space:]]*} == "$head" ]] || die 'Checkout differs from GitHub main. Review and update it before continuing.'
print "Public main and local checkout match at ${head[1,10]}."

if (( !check )); then
  "$repo/test.zsh"
  "$repo/install" "${install_flags[@]}" --backup
  confirm 'Apply this preview, backing up conflicting files?'
  "$repo/install" "${install_flags[@]}" --backup --apply
fi

# Preview again to catch missing or changed files, including optional groups.
preview=$("$repo/install" "${install_flags[@]}")
if [[ $preview == *$'\nCreate '* || $preview == *$'\nConflict '* ]]; then
  print -r -- "$preview"
  die 'Installed files differ from this checkout. Review the preview before replacing local changes.'
fi

for mode in -lic -ic; do
  /bin/zsh "$mode" '
    [[ $_mac_dotfiles -ef "$HOME/dotfiles" && -f ~/.config/zsh/projects.zsh ]] &&
    [[ $functions_source[prompt_pure_setup] -ef "$HOME/dotfiles/vendor/pure/prompt_pure_setup" ]] &&
    (( $+functions[async_start_worker] && $+functions[compdef] )) &&
    alias dots l ll la >/dev/null
  ' </dev/null || die "Shell verification failed in zsh $mode."
done
print 'Verified interactive login and non-login Zsh, shortcuts, completion and bundled Pure.'
if [[ -f $HOME/.zprofile ]]; then print 'An existing ~/.zprofile is still present. Review it separately.'; fi
if ! git -C "$repo" config --get user.name >/dev/null || ! git -C "$repo" config --get user.email >/dev/null; then
  print 'Git author details are incomplete. Set an approved name and email before committing.'
fi
print 'Still verify the approved work accounts, project tools, VPN and notes on this device.'

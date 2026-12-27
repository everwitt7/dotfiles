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

check=0 full=0 previous=''
typeset -a install_flags=()
for flag in "$@"; do
  case $flag in
    --check) check=1 ;;
    --from=*) previous=${flag#--from=} ;;
    --all) install_flags=(--all) ;;
    --setup) full=1; install_flags=(--all) ;;
    *) die 'Usage: /bin/zsh -f bootstrap.zsh [--check] [--all | --setup]' ;;
  esac
done

if (( full )); then install_flags+=(--maintenance); fi
if [[ -n $previous ]]; then install_flags+=("--from=$previous"); fi

[[ $OSTYPE == darwin* && $EUID != 0 && $HOME == /* && $HOME != / ]] ||
  die 'Run as your regular macOS account, without sudo.'
repo="$HOME/dotfiles"
url=https://github.com/everwitt7/dotfiles.git
if [[ -e $repo || -L $repo ]]; then
  [[ ! -L $repo && -d $repo/.git ]] || die 'Existing ~/dotfiles is not a regular clone. Left untouched.'
elif (( check )); then
  die 'Missing ~/dotfiles. Run bootstrap without --check first.'
fi

# A fresh Mac may have neither Git nor Homebrew. The official installer
# can install Apple's Command Line Tools before we need Git for the clone.
find_brew() {
  local candidate
  for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x $candidate ]]; then
      brew_bin=$candidate
      return 0
    fi
  done
  return 1
}

ensure_brew() {
  if find_brew; then return 0; fi
  (( !check )) || die 'Homebrew is missing. Run ~/dotfiles/setup.'
  local installer
  installer=$(/usr/bin/curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh) ||
    die 'Could not download the Homebrew installer.'
  [[ -n $installer ]] || die 'Received an empty Homebrew installer.'
  /bin/bash -c "$installer" || die 'Homebrew installation failed. Resolve the error and rerun setup.'
  find_brew || die 'Homebrew was not found in either standard Mac location.'
  print 'Skip the suggested .zprofile commands. The shared Zsh paths handle Homebrew.'
}

git_ready() {
  /usr/bin/xcode-select -p >/dev/null 2>&1 && /usr/bin/xcrun --find git >/dev/null 2>&1
}

if ! git_ready; then
  (( !check )) || die 'Missing Apple Command Line Tools.'
  if (( full )) && ! find_brew; then
    confirm 'Install Homebrew and any required Apple Command Line Tools?'
    ensure_brew
  else
    confirm 'Request Apple Command Line Tools?'
    /usr/bin/xcode-select --install
    read -r '?Finish the Apple installer, then press Return to continue. '
  fi
  git_ready || die 'Apple Command Line Tools are unavailable. Finish installation and rerun setup.'
fi

export GIT_TERMINAL_PROMPT=0
if [[ ! -d $repo ]]; then
  (umask 077; git -c credential.helper= clone "$url" "$repo")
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

manage_agent=$full
if [[ -n $previous && -e $HOME/Library/LaunchAgents/local.dotfiles.brewup.plist ]]; then
  manage_agent=0
fi

if (( !check )); then
  "$repo/test.zsh"
  "$repo/install" "${install_flags[@]}" --backup
  if (( full )); then
    print 'Full package list:'
    cat "$repo/Brewfile"
    if (( manage_agent )); then print 'Enable weekly Homebrew updates and cleanup on Sundays at 10:00 local time.'; fi
    confirm 'Proceed with this plan, including missing packages and configuration backups?'
  else
    confirm 'Apply this preview, backing up conflicting files?'
  fi
fi

if (( full )); then
  ensure_brew
  # The current process started before .zshrc existed. Use the detected
  # prefix directly without loading project hooks or editing a profile.
  (
    path=("${brew_bin:h}" "${brew_bin:h:h}/sbin" "${path[@]}")
    if (( !check )); then
      "$brew_bin" bundle install --no-upgrade --file="$repo/Brewfile" ||
        die 'Package installation incomplete. Fix the errors above and rerun ~/dotfiles/setup.'
    fi
    HOMEBREW_NO_AUTO_UPDATE=1 "$brew_bin" bundle check --no-upgrade --verbose --file="$repo/Brewfile" ||
      die 'Some Brewfile dependencies are missing. Run ~/dotfiles/setup to retry.'
  )
fi

if (( !check )); then
  "$repo/install" "${install_flags[@]}" --backup --apply
fi

# Preview again to catch missing or changed files, including optional groups.
preview=$("$repo/install" "${install_flags[@]}")
if [[ $preview == *$'\nCreate '* || $preview == *$'\nConflict '* ]]; then
  print -r -- "$preview"
  die 'Installed files differ from this checkout. Review the preview before replacing local changes.'
fi

if (( manage_agent )); then
  if (( !check )); then "$HOME/bin/brewup" --enable; fi
  "$HOME/bin/brewup" --status >/dev/null || die 'Weekly maintenance is not loaded.'
fi

for mode in -lic -ic; do
  EXPECTED_BREW=${brew_bin:-} /bin/zsh "$mode" '
    [[ -z $EXPECTED_BREW || ${commands[brew]:-} -ef $EXPECTED_BREW ]] &&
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
if (( full && !check )) && [[ -z $previous ]]; then
  print 'Optional 1Password extension: choose a profile, then run ~/dotfiles/setup --extensions brave or ~/dotfiles/setup --extensions chrome.'
fi
print 'Still verify the approved work accounts, project tools, VPN and notes on this device.'

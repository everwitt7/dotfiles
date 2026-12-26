#!/bin/zsh -f
emulate -LR zsh
setopt errexit pipefail nounset
root=${0:A:h}
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/test home"
repo="$tmp/a clone with spaces"
mkdir "$HOME" "$repo"
cp -R "$root"/{install,zsh,git,terminal,zed} "$repo/"
cd "$repo"
for script in install zsh/*.zsh; do /bin/zsh -n "$script"; done
./install --all >/dev/null
[[ -z $(ls -A "$HOME") ]]
./install --all --apply >/dev/null
[[ $(./install --all --apply | grep -c '^Current') == 9 ]]
cmp zed/settings.json "$HOME/.config/zed/settings.json"
cmp terminal/tmux.conf "$HOME/.tmux.conf"
[[ $(git config --global --get alias.st) == status ]]

# Both startup modes should load one copy of each appropriate hook.
print '(( ++profile_count ))' > "$HOME/.zprofile.local"
print '(( ++interactive_count ))' > "$HOME/.zshrc.local"
run_shell() {
  env -i HOME="$HOME" PATH=/usr/bin:/bin:/usr/sbin:/sbin TERM=xterm-256color \
    SSH_AUTH_SOCK=/test/socket /bin/zsh "$@" </dev/null
}
for flags in -lic -ic; do
  run_shell "$flags" '
    [[ $profile_count == 1 && $interactive_count == 1 ]] &&
    [[ $SSH_AUTH_SOCK == /test/socket && -n $PROMPT ]] &&
    [[ $aliases[gst] == "git status" && $_mac_dotfiles == "$PWD" ]] &&
    [[ $path[(Ie)$HOME/.local/bin] -gt 0 ]] &&
    unique_paths=("${(@u)path}") && (( $#path == $#unique_paths ))
  '
done
run_shell -lc '[[ $profile_count == 1 && -z $interactive_count && -z $aliases[gst] ]]'
print 'Local content' > "$HOME/.zshrc"
print 'Other content' > "$HOME/.config/git/config"
if ./install --git --apply >/dev/null 2>&1; then exit 1; fi
[[ $(<"$HOME/.zshrc") == 'Local content' ]]
./install --git --backup --apply >/dev/null
backups=("$HOME"/.dotfiles-backup.*)
[[ ${#backups} == 1 && $(<"$backups[1]/.zshrc") == 'Local content' ]]
[[ $(<"$backups[1]/.config/git/config") == 'Other content' ]]
[[ $(<"$HOME/.zprofile.local") == '(( ++profile_count ))' ]]
ln -sf "$HOME/.zprofile.local" "$HOME/.zshrc"
if ./install --backup --apply >/dev/null 2>&1; then exit 1; fi
[[ -L "$HOME/.zshrc" ]]
print 'Passed startup, optional configs, dry run, repeat install, conflicts, backups and symlink checks.'

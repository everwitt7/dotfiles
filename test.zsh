#!/bin/zsh -f
emulate -LR zsh
setopt errexit pipefail nounset
root=${0:A:h}
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export HOME="$tmp/test home"
repo="$tmp/a clone with spaces"
mkdir "$HOME" "$repo"
cp -R "$root"/{install,zsh,git,terminal,zed,t3,vendor} "$repo/"
cd "$repo"
for script in "$root/bootstrap.zsh" install zsh/zshrc zsh/*.zsh vendor/pure/{async,prompt_pure_setup}; do /bin/zsh -n "$script"; done
./install --all >/dev/null
[[ -z $(ls -A "$HOME") ]]
./install --all --apply >/dev/null
[[ ! -e "$HOME/.zprofile" && -f "$HOME/.zshrc" ]]
[[ -f "$HOME/.config/zsh/projects.zsh" ]]
[[ $(./install --all --apply | grep -c '^Current') == 9 ]]
cmp zed/settings.json "$HOME/.config/zed/settings.json"
cmp zed/keymap.json "$HOME/.config/zed/keymap.json"
[[ ! -e "$HOME/.t3" ]]
cmp terminal/tmux.conf "$HOME/.tmux.conf"
[[ $(git config --global --get alias.st) == status ]]

# A project with spaces and a machine-specific hook survive a reinstall.
mkdir -p "$HOME/example project/bin"
cat > "$HOME/.config/zsh/projects.zsh" <<'PROJECT'
(( ++project_count ))
path=("$HOME/example project/bin" "$HOME/bin" "${path[@]}")
PROJECT
./install --all --backup --apply >/dev/null
print '(( ++interactive_count ))' > "$HOME/.zshrc.local"
run_shell() {
  env -i HOME="$HOME" PATH=/usr/bin:/bin:/usr/sbin:/sbin TERM=xterm-256color \
    SSH_AUTH_SOCK=/test/socket /bin/zsh "$@" </dev/null
}
for flags in -lic -ic; do
  run_shell "$flags" '
    [[ $project_count == 1 && $interactive_count == 1 ]] &&
    [[ $path[1] == "$HOME/example project/bin" ]] &&
    [[ $aliases[l] == "ls -lh --color=auto" && $aliases[ll] == l && $aliases[la] == *-lah* ]] &&
    (( $+functions[compdef] && $+functions[prompt_pure_setup] && $+functions[async_start_worker] )) &&
    [[ $functions_source[prompt_pure_setup] == "$PWD/vendor/pure/prompt_pure_setup" ]] &&
    [[ $SSH_AUTH_SOCK == /test/socket && -n $PROMPT ]] &&
    [[ $aliases[gst] == "git status" && $_mac_dotfiles == "$PWD" ]] &&
    [[ $path[(Ie)$HOME/.local/bin] -gt 0 ]] &&
    unique_paths=("${(@u)path}") && (( $#path == $#unique_paths ))
  '
done
run_shell -lc '[[ -z $project_count && -z $interactive_count && -z $aliases[gst] ]]'
run_shell -lc 'source ./zsh/paths.zsh && [[ $project_count == 1 && -z $interactive_count ]]'
print 'Local content' > "$HOME/.zshrc"
print 'Other content' > "$HOME/.config/git/config"
if ./install --git --apply >/dev/null 2>&1; then exit 1; fi
[[ $(<"$HOME/.zshrc") == 'Local content' ]]
./install --git --backup --apply >/dev/null
backups=("$HOME"/.dotfiles-backup.*)
[[ ${#backups} == 1 && $(<"$backups[1]/.zshrc") == 'Local content' ]]
[[ $(<"$backups[1]/.config/git/config") == 'Other content' ]]
[[ $(<"$HOME/.zshrc.local") == '(( ++interactive_count ))' ]]
ln -sf "$HOME/.zshrc.local" "$HOME/.zshrc"
if ./install --backup --apply >/dev/null 2>&1; then exit 1; fi
[[ -L "$HOME/.zshrc" ]]

# Test --check offline. Redirect only the public HTTPS URL to a local Git fixture.
export HOME="$tmp/fresh home"
clone="$HOME/dotfiles"
mkdir -p "$HOME"
cp -R "$repo" "$clone"
git -C "$clone" init -q -b main
git -C "$clone" add .
git -C "$clone" -c user.name=Test -c user.email=test@example.invalid commit -qm fixture
url=https://github.com/everwitt7/dotfiles.git
git -C "$clone" remote add origin "$url"
git -C "$clone" config "url.file://$clone.insteadOf" "$url"
"$clone/install" --apply >/dev/null
check_bootstrap() {
  env -i HOME="$HOME" PATH=/usr/bin:/bin:/usr/sbin:/sbin TERM=xterm-256color \
    GIT_ALLOW_PROTOCOL=file "$root/bootstrap.zsh" --check </dev/null
}
check_bootstrap >/dev/null
git -C "$clone" remote set-url origin git@github.com:everwitt7/dotfiles.git
check_bootstrap >/dev/null
git -C "$clone" remote set-url origin https://example.invalid/another.git
if check_bootstrap >/dev/null 2>&1; then
  print -u2 'Accepted an unexpected origin.'
  exit 1
fi
print 'Passed anonymous setup checks, startup, optional configs, dry run, repeat install, conflicts, backups and symlink checks.'

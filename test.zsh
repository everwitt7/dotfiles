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
# Exercise startup without invoking Homebrew from either host prefix.
sed -e 's|/opt/homebrew|"$HOME"/opt/homebrew|g' \
    -e 's|/usr/local|"$HOME"/usr/local|g' "$root/zsh/paths.zsh" > zsh/paths.zsh
grep -Fxq 'cask "1password"' "$root/Brewfile" || { print -u2 'Missing 1Password cask.'; exit 1; }
if grep -Eq '^cask "bitwarden"' "$root/Brewfile"; then exit 1; fi

# Exercise only the extension shortcut. Neither a browser nor setup should run.
sed 's|/usr/bin/open|/usr/bin/printf "%s\\n"|g' "$root/setup" > "$tmp/setup-test"
expected='https://chromewebstore.google.com/detail/aeblfdkhhhdcdjpifhhbdiojplfjncoa'
for browser in brave chrome; do
  case $browser in
    brave) app='Brave Browser' ;;
    chrome) app='Google Chrome' ;;
  esac
  [[ $(/bin/zsh -f "$tmp/setup-test" --extensions "$browser") == $'-a\n'"$app"$'\n'"$expected" ]]
done
if /bin/zsh -f "$tmp/setup-test" --extensions unknown 2>/dev/null; then exit 1; fi
plutil -lint "$root/maintenance/local.dotfiles.brewup.plist" >/dev/null
for script in "$root/maintenance/brewup" "$root/setup" "$root/bootstrap.zsh" install zsh/zshrc zsh/*.zsh vendor/pure/{async,prompt_pure_setup}; do /bin/zsh -n "$script"; done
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

# Simulate a fresh Mac offline. Only the fixture uses a fake prefix, installer
# download and CLT probe. Never run package installs against the host prefix.
export HOME="$tmp/setup home"
mkdir -p "$HOME"
git config --global "url.file://$clone.insteadOf" "$url"
cp "$root"/{Brewfile,setup} "$clone/"
cp -R "$root/maintenance" "$clone/"
sed -e 's|/bin/launchctl|"$HOME"/launchctl|g' \
    -e 's|^path=(.*|path=("$HOME/opt/homebrew/bin" /usr/bin /bin)|' \
    "$root/maintenance/brewup" > "$clone/maintenance/brewup"
if grep -Eq '/bin/launchctl|/usr/local/bin|/opt/homebrew/bin ' "$clone/maintenance/brewup"; then exit 1; fi
cat > "$HOME/launchctl" <<'LAUNCH'
#!/bin/zsh -f
case $1 in
  enable|disable) exit 0 ;;
  print) [[ -e $HOME/loaded ]] ;;
  bootstrap) [[ -f $3 ]] && touch "$HOME/loaded" ;;
  bootout) rm "$HOME/loaded" ;;
  *) exit 1 ;;
esac
LAUNCH
chmod +x "$HOME/launchctl"
sed -e 's|/opt/homebrew|"$HOME"/opt/homebrew|g' \
    -e 's|/usr/local|"$HOME"/usr/local|g' \
    -e 's|/usr/bin/curl|"$HOME"/download|g' \
    -e 's|/usr/bin/xcode-select -p|test -e "$HOME/tools"|g' \
    -e 's/\[\[ -t 0 \]\]/true/' "$root/bootstrap.zsh" > "$clone/bootstrap.zsh"
sed -e 's|/opt/homebrew|"$HOME"/opt/homebrew|g' \
    -e 's|/usr/local|"$HOME"/usr/local|g' "$root/zsh/paths.zsh" > "$clone/zsh/paths.zsh"
printf '%s\n' '#!/bin/zsh -f' 'exit 0' > "$clone/test.zsh"
chmod +x "$clone"/{bootstrap.zsh,test.zsh}
git -C "$clone" add .
git -C "$clone" -c user.name=Test -c user.email=test@example.invalid commit -qm setup
cat > "$HOME/download" <<'DOWNLOAD'
#!/bin/zsh -f
[[ $2 == https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh ]] || exit 1
print 'mkdir -p "$HOME/opt/homebrew/bin" && cp "$HOME/brew" "$HOME/opt/homebrew/bin/" && touch "$HOME/tools"'
print download >> "$HOME/log"
DOWNLOAD
cat > "$HOME/brew" <<'BREW'
#!/bin/zsh -f
if [[ $1 == (update|upgrade|autoremove|cleanup) ]]; then
  print -r -- "$*" >> "$HOME/actions"
  exit 0
fi
if [[ $1 == shellenv ]]; then
  print 'export PATH="$HOME/opt/homebrew/bin:$PATH"'
  exit 0
fi
[[ $1 == bundle && $3 == --no-upgrade && ${@[-1]} == "--file=$HOME/dotfiles/Brewfile" ]] || exit 1
[[ $commands[brew] -ef $0 ]] || exit 1
print "$2" >> "$HOME/log"
case $2 in
  install) [[ ! -e $HOME/fail ]] && touch "$HOME/installed" ;;
  check) [[ -e $HOME/installed ]] ;;
  *) exit 1 ;;
esac
BREW
chmod +x "$HOME"/{download,brew}
sandbox_setup() {
  env -i HOME="$HOME" PATH=/usr/bin:/bin:/usr/sbin:/sbin TERM=xterm-256color \
    GIT_ALLOW_PROTOCOL=file "$@" >/dev/null
}
touch "$HOME/fail"
if sandbox_setup "$clone/bootstrap.zsh" --setup <<<$'y\ny' 2>"$tmp/failure"; then exit 1; fi
grep -q 'Package installation incomplete' "$tmp/failure" || { cat "$tmp/failure"; exit 1; }
[[ ! -e $HOME/.zshrc && ! -e $HOME/.zprofile ]]
rm "$HOME/fail"
sandbox_setup "$HOME/dotfiles/setup" <<<y
[[ -f $HOME/.config/zed/settings.json && ! -e $HOME/.zprofile ]]
sandbox_setup "$HOME/dotfiles/setup" --check </dev/null
[[ $(<"$HOME/log") == $'download\ninstall\ninstall\ncheck\ncheck' ]]
[[ -e $HOME/loaded && -x $HOME/bin/brewup && ! -e $HOME/actions ]]
sandbox_setup "$HOME/bin/brewup" --dry-run
[[ $(<"$HOME/actions") == $'upgrade --dry-run\nautoremove --dry-run\ncleanup --dry-run' ]]
: > "$HOME/actions"
sandbox_setup "$HOME/bin/brewup" --scheduled
[[ $(<"$HOME/actions") == $'update\nupgrade\nautoremove\ncleanup' ]]
grep -q 'exit code 0' "$HOME/Library/Logs/brewup.log"
sandbox_setup "$HOME/bin/brewup" --disable
[[ ! -e $HOME/loaded ]]
# One incoming preference should update, the edited one should survive.
print 'local preferences' > "$HOME/.config/zed/settings.json"
print '// new shared preferences' >> "$clone/zed/settings.json"
print -r -- '-- new terminal settings' >> "$clone/terminal/wezterm.lua"
git -C "$clone" -c user.name=Test -c user.email=test@example.invalid commit -qam update
sandbox_setup "$HOME/dotfiles/setup" --update <<<y
[[ $(<"$HOME/.config/zed/settings.json") == 'local preferences' && ! -e $HOME/loaded ]]
cmp "$clone/terminal/wezterm.lua" "$HOME/.config/wezterm/wezterm.lua"
# A manual pull before dotsup still leaves the previous installed copy.
git -C "$clone" show HEAD~1:terminal/wezterm.lua > "$HOME/.config/wezterm/wezterm.lua"
sandbox_setup "$HOME/dotfiles/setup" --update <<<y
cmp "$clone/terminal/wezterm.lua" "$HOME/.config/wezterm/wezterm.lua"
[[ $(<"$HOME/.config/zed/settings.json") == 'local preferences' ]]
# A focused repair backs up WezTerm without touching any other config.
export HOME="$tmp/wezterm only"
mkdir -p "$HOME/.config/wezterm"
print 'custom' > "$HOME/.config/wezterm/wezterm.lua"
"$root/install" --wezterm-only --backup --apply >/dev/null
cmp "$root/terminal/wezterm.lua" "$HOME/.config/wezterm/wezterm.lua"
backups=("$HOME"/.dotfiles-backup.*)
[[ $(<"$backups[1]/.config/wezterm/wezterm.lua") == custom ]]
[[ ! -e $HOME/.zshrc && ! -e $HOME/.tmux.conf && ! -e $HOME/.config/zsh && ! -e $HOME/.config/ghostty ]]
print 'Passed fresh setup, retry, check-only mode, maintenance, incremental update, startup, backups and symlink checks.'

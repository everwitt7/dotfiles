# Mac dotfiles

## Set up a new Mac

Run this in Terminal as your regular user. It downloads and executes the public [bootstrap script](bootstrap.zsh). No GitHub login, SSH key, Git or Homebrew installation is needed to start.

```sh
bootstrap=$(curl -fsSL https://raw.githubusercontent.com/everwitt7/dotfiles/main/bootstrap.zsh) && /bin/zsh -f -c "$bootstrap" -- --setup
```

If you prefer to review a local copy first, download [bootstrap.zsh](https://github.com/everwitt7/dotfiles/blob/main/bootstrap.zsh) and run `/bin/zsh -f ~/Downloads/bootstrap.zsh --setup`. From an existing, up-to-date checkout, use **`~/dotfiles/setup`**.

1. The script checks for Apple's Command Line Tools and uses the [official Homebrew installer](https://brew.sh/) if needed. Follow any macOS installation or administrator prompts. Skip Homebrew's suggestion to edit `.zprofile`.
2. It clones the repo into `~/dotfiles` if missing, verifies it against public main over HTTPS and tests the installer in a temporary home.
3. Review the file preview and [Brewfile](Brewfile). When you approve, setup installs missing packages with `brew bundle install --no-upgrade` and checks the result. The full list targets macOS 15 or newer on Apple silicon.
4. It applies Zsh, Git, terminal and Zed settings, backs up conflicts, preserves the local project list and enables [weekly maintenance](#maintenance). Open a new terminal afterwards.

If a package fails, fix the reported issue and rerun `~/dotfiles/setup`. If the repo hasn't been cloned yet, repeat the first command. The script leaves existing Git remotes in place and stops on a dirty or outdated checkout.

For **configuration only**, run `~/dotfiles/bootstrap.zsh` for Zsh or add `--all` for Git, terminals and Zed. Both skip Homebrew and scheduling.

### 1Password in Brave and Chrome

Full setup installs the 1Password desktop app. Existing password managers and saved logins stay in place. Sign in to the approved 1Password account on this device.

Select the intended browser profile, then run the matching command. Each opens the [official 1Password listing](https://chromewebstore.google.com/detail/aeblfdkhhhdcdjpifhhbdiojplfjncoa) without running package setup.

```sh
~/dotfiles/setup --extensions brave
~/dotfiles/setup --extensions chrome
```

Confirm the profile and publisher (AgileBits Inc), review permissions and add the extension. Repeat for each profile that needs it. Verify saving and autofill with one login before disabling competing password prompts. Keep personal vaults off work-only devices.

### Verify setup

Run `~/dotfiles/setup --check` for the full setup. For configuration only, run `~/dotfiles/bootstrap.zsh --check` with the same `--all` selection. The checks require network access and report missing packages, inactive maintenance or file differences for the selected setup. They do not install anything. Verify logins, project tools, VPN access and note syncing separately.

## Manual or offline install

From an existing clone, skip straight to the preview. For offline setup, first clone a transferred bundle with `git clone ~/Downloads/dotfiles.bundle ~/dotfiles`.

Preview first. Start with Zsh alone or include any combination of optional groups.

```sh
cd ~/dotfiles
./test.zsh
./install
./install --apply
```

Open a fresh terminal after installation. Run `dots` to check the checkout path and `alias l ll la` to check the shortcuts. The Git branch should appear in the prompt.

| Option | Adds |
| --- | --- |
| `--git` | Git aliases and defaults in `~/.config/git/config`, plus global ignores |
| `--terminal` | tmux, WezTerm and Ghostty settings |
| `--zed` | Zed keymap and editor defaults without saved remote connections |
| `--all` | All three groups alongside Zsh |

For example, run `./install --git --terminal` to preview, then repeat with `--apply`. Review any conflicts. One conflict stops the entire install before writing. Use `--backup --apply` to save conflicting originals under a private `~/.dotfiles-backup.*` folder and replace them. Restore any needed local customizations before closing the original terminal. Existing symlinks or redirected parent directories require manual review.

For rollback, copy the original files from the printed backup path back to the same relative paths under your home directory. For example, use `cp -p "$backup/.zshrc" ~/.zshrc` after setting `backup` to that path. Files reported as **Create** had no original. Move them aside if rolling back. Keep backups private.

## Where to edit

The only Zsh startup file installed is `~/.zshrc`. It points to [zsh/zshrc](zsh/zshrc) in this clone. Edit the following files directly, then open a new terminal. Use `dots` to enter this checkout or `src` to replace the current shell with a fresh login shell.

| Change | File |
| --- | --- |
| Shared shortcuts such as `l`, `ll`, `la` and `gst` | [zsh/aliases.zsh](zsh/aliases.zsh) |
| Homebrew, shared executable directories and PATH order | [zsh/paths.zsh](zsh/paths.zsh) |
| Project directories and trusted workspace loaders on this Mac | `~/.config/zsh/projects.zsh` |
| Prompt colors and Git display | [zsh/prompt.zsh](zsh/prompt.zsh) |
| Completion and load order | [zsh/zshrc](zsh/zshrc) |
| Machine-specific shortcuts or language managers | `~/.zshrc.local` |

The installer creates your project list once from [the example](zsh/projects.example.zsh). Subsequent installs preserve your edits, even with `--backup`. Add projects there as needed. For example, to add a CLI directory and a separate workspace with its own shell functions, use the following.

```zsh
path=("$HOME/tools/bin" "${path[@]}")
if [[ -r ~/example/dev/shell/example.zsh ]]; then
  source ~/example/dev/shell/example.zsh
fi
```

Zsh mirrors `path` into `PATH`. Earlier directories take priority and duplicates are removed. Source only trusted loaders. For shared changes across machines, edit the tracked paths and aliases instead of the local files.

### Why there is no .zprofile

Zsh reads `~/.zprofile` for login shells, including non-interactive ones. Use it for environment settings that must run specifically at login. Zsh reads `~/.zshrc` for every interactive shell. It loads [zsh/paths.zsh](zsh/paths.zsh), which runs `brew shellenv zsh` from the standard Apple silicon or Intel prefix. Setup leaves any existing profile untouched.

Interactive login and non-login terminals load the same setup. Scripts and plain `zsh -lc` inherit their parent's environment. If a job starts with an empty environment and needs the project paths, load them explicitly, for example `zsh -lc 'source ~/dotfiles/zsh/paths.zsh && command -v example'`. SSH reuses the system agent.

### Prompt

Two runtime files from [Pure v1.22.0](https://github.com/sindresorhus/pure/tree/v1.22.0) are included under [vendor/pure](vendor/pure). They are the upstream `pure.zsh` and `async.zsh`, named `prompt_pure_setup` and `async` for Zsh autoloading. See the [Pure license](vendor/pure/LICENSE) and [zsh-async license](vendor/pure/LICENSE-async). No second checkout, plugin manager or prompt installation is needed. To upgrade, review and replace the pair together, check the licenses and run the tests.

### App settings

Track settings you want on every Mac. Keep accounts, project paths, remote connections and history on each device.

- **Zed** has [editor settings](zed/settings.json) and [keybindings](zed/keymap.json). Preview with `./install --zed` and apply with `./install --zed --apply`. The installer copies both files into `~/.config/zed/`.
- **T3 Code** has an [empty example](t3/settings.example.json) for future shared preferences. The installer leaves T3 untouched, even with `--all`.

### Homebrew packages

Full setup runs Homebrew Bundle for the enabled entries in the [Brewfile](Brewfile), including Google Cloud CLI, VPN clients and personal apps.

To manage packages separately, preview the list and run the last command to install the missing entries.

```sh
cd ~/dotfiles
brew bundle list --all
brew bundle install --no-upgrade
```

For a smaller setup, install individual packages such as `brew install --cask zed`. This keeps the checkout clean for `bootstrap.zsh --check`.

- **ChatGPT** includes Codex desktop. The separate **Codex** cask puts the `codex` command on your shell's PATH.
- **Wispr Flow** is the default dictation app. Hex and its third-party tap stay commented out until Hex proves it can replace Wispr Flow for both notes and coding prompts.

The font package includes JetBrains Mono and JetBrains Mono NL for Obsidian. WezTerm uses its default font family at 14 pt.

Keep Git identity and conditional includes in `~/.gitconfig`. Existing settings there take precedence over the shared defaults. Check the author from inside each checkout with `git var GIT_AUTHOR_IDENT` before committing. Store credentials in the approved credential manager, outside these files.

## Update

Run **`dotsup`** in a new terminal, or use `~/dotfiles/setup --update`. This pulls public main with a fast-forward only, then previews the plan. It requires a clean checkout on main. To review incoming code first, use `git fetch origin` and `git diff HEAD..origin/main` in the checkout. Zsh loads tracked scripts directly the next time it starts.

- Homebrew installs **any missing entries** from the current Brewfile. It skips routine upgrades of installed packages. Dependencies may still change if required. Removing an entry from the Brewfile leaves the installed app in place.
- Matching files stay untouched. New Git, terminal and Zed defaults replace copies that exactly match a previous version of the same file, even after a separate pull. Edited copies show up as **Keep local** for manual merging. A full `~/dotfiles/setup` offers to back up and replace those edits.
- A previously disabled maintenance schedule stays disabled during updates. A full setup enables it again.

### Refresh WezTerm alone

A plain `git pull` changes the checkout. WezTerm reads a separate copy at `~/.config/wezterm/wezterm.lua`. To back up and replace just that copy, run the following from the updated checkout.

```sh
./install --wezterm-only --backup --apply
```

Press **Ctrl+Shift+R** in WezTerm to reload. If the old font persists, check [WezTerm's config search order](https://wezterm.org/config/files.html) for overrides.

### Offline snapshots

A bundle is a snapshot. To switch a bundle clone to GitHub, run `git remote set-url origin https://github.com/everwitt7/dotfiles.git`. Run `./test.zsh` for offline tests in temporary homes with simulated package installs and scheduling.

## Maintenance

The [LaunchAgent](maintenance/local.dotfiles.brewup.plist) runs [brewup](maintenance/brewup) as the logged-in user on Sundays at 10:00 local time. It has no startup trigger. The latest scheduled run writes to `~/Library/Logs/brewup.log`. If an app needs administrator approval or must be closed, run `brewup` interactively.

| Command | Effect |
| --- | --- |
| `brewup` | Refresh Homebrew, upgrade eligible formulae and casks, then clean up |
| `brewup --dry-run` | Preview upgrades and cleanup using current package metadata |
| `brewclean` or `brewclean --dry-run` | Run or preview cleanup only |
| `brewup --status` | Show the log path and launchd job details |
| `brewup --disable` or `brewup --enable` | Turn the weekly job off or on |

Cleanup uses `brew autoremove` for unneeded dependencies and `brew cleanup` for old versions and stale downloads. An app's absence from the Brewfile never triggers its removal. The scheduled job asks Homebrew to leave running apps open. Self-updating apps generally manage their own versions.

For maintenance alone, review `./install --maintenance` in the checkout. It includes the base Zsh setup, the executable in `~/bin` and the LaunchAgent in `~/Library/LaunchAgents`. Apply with `./install --maintenance --backup --apply`, then run `~/bin/brewup --enable` to load the job immediately.

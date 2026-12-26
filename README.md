# Mac dotfiles

A small Zsh setup for macOS. The installer requires the system Zsh and standard Mac command-line tools. It works without Homebrew or any project directories.

## Set up a new Mac

With Git installed, run this in Terminal as your regular user. The public HTTPS clone needs no GitHub login, SSH key or GitHub CLI.

```sh
git clone https://github.com/everwitt7/dotfiles.git ~/dotfiles && ~/dotfiles/bootstrap.zsh
```

If Git is missing, download [bootstrap.zsh](https://github.com/everwitt7/dotfiles/blob/main/bootstrap.zsh) with **Download raw file**, review it and run `/bin/zsh -f ~/Downloads/bootstrap.zsh`. It offers to request Apple Command Line Tools. Finish the Apple installer and run the same command again. The script clones the repository if needed.

Review the preview before approving the installation. The default installs Zsh. Add `--all` to include Git, terminal and Zed settings. Conflicting files are backed up and your local project list is preserved. Install applications separately with [Homebrew Bundle](#homebrew-packages).

For an existing clone, run `~/dotfiles/bootstrap.zsh` directly. It checks that the checkout is clean and matches the public main branch. It leaves existing Git remotes in place. Pushing changes still requires write access.

### Verify setup

Open a new terminal and run the following. Append `--all` if you installed every group.

```sh
~/dotfiles/bootstrap.zsh --check
```

The check compares your revision with GitHub over HTTPS and checks the installed files, shortcuts, completion and Pure in both interactive Zsh modes. It requires a network connection. Verify any work logins, project tools, VPN access and note syncing separately.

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

Interactive login and non-login terminals load the same setup. Scripts and plain `zsh -lc` inherit their parent's environment. If a job starts with an empty environment and needs the project paths, load them explicitly, for example `zsh -lc 'source ~/dotfiles/zsh/paths.zsh && command -v example'`. SSH reuses the system agent.

### Prompt

Two runtime files from [Pure v1.22.0](https://github.com/sindresorhus/pure/tree/v1.22.0) are included under [vendor/pure](vendor/pure). They are the upstream `pure.zsh` and `async.zsh`, named `prompt_pure_setup` and `async` for Zsh autoloading. See the [Pure license](vendor/pure/LICENSE) and [zsh-async license](vendor/pure/LICENSE-async). No second checkout, plugin manager or prompt installation is needed. To upgrade, review and replace the pair together, check the licenses and run the tests.

### App settings

Track settings you want on every Mac. Keep accounts, project paths, remote connections and history on each device.

- **Zed** has [editor settings](zed/settings.json) and [keybindings](zed/keymap.json). Preview with `./install --zed` and apply with `./install --zed --apply`. The installer copies both files into `~/.config/zed/`.
- **T3 Code** has an [empty example](t3/settings.example.json) for future shared preferences. The installer leaves T3 untouched, even with `--all`.

### Homebrew packages

The [Brewfile](Brewfile) enables every listed package, including Google Cloud CLI, VPN clients and personal apps. The sections are for readability. Neither the installer nor the bootstrap script runs Homebrew Bundle.

With Homebrew installed, preview the list first. Run the last command to install the full selection.

```sh
cd ~/dotfiles
brew bundle list --all
brew bundle install --no-upgrade
```

For a smaller setup, install individual packages such as `brew install --cask zed`. This keeps the checkout clean for `bootstrap.zsh --check`.

- **ChatGPT** includes Codex desktop. The separate **Codex** cask puts the `codex` command on your shell's PATH.
- **Hex** uses the third-party `anomalyco/tap` and requires Apple silicon and macOS 15 or later.

The font package includes JetBrains Mono and JetBrains Mono NL. The WezTerm preset requests Zed Mono. If that font is unavailable, select JetBrains Mono in your local WezTerm settings.

Keep Git identity and conditional includes in `~/.gitconfig`. Existing settings there take precedence over the shared defaults. Check the author from inside each checkout with `git var GIT_AUTHOR_IDENT` before committing. Store credentials in the approved credential manager, outside these files.

## Update

The Zsh loader points into this checkout. Review incoming changes before updating because they run in your next shell. For a hosted clone, use `git fetch origin`, review `git diff HEAD..origin/main`, then run `git merge --ff-only origin/main`. A bundle is a snapshot. To switch a bundle clone to a hosted repository, run `git remote set-url origin https://github.com/everwitt7/dotfiles.git`.

Git, terminal and Zed files are local copies so tool-written changes stay local. Run the same installer preview to compare those copies after updates. Merge changes you want to keep before replacing them. If this checkout moves, reinstall the loader from the new path.

Run `./test.zsh` to check startup and installation in a temporary home directory.

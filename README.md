# Mac dotfiles

A small Zsh setup for macOS. The installer requires the system Zsh and standard Mac command-line tools. It works without Homebrew or any project directories.

## First login on a new Mac

Use this route if the Mac can access the private repo as `everwitt7`. For managed devices, check that this account, Homebrew and GitHub CLI are allowed. Have your second factor available independently of the old Mac. No personal Apple Account or copied SSH key is needed for this route.

1. Sign in to GitHub in a browser. Review [bootstrap.zsh](https://github.com/everwitt7/dotfiles/blob/main/bootstrap.zsh) and choose **Download raw file**. Save it in Downloads with the name `bootstrap.zsh`.
2. Open Terminal and run the following command as your regular user.

```sh
/bin/zsh -f ~/Downloads/bootstrap.zsh
```

3. Approve any required setup steps. If Apple Command Line Tools are missing, finish the Apple installer and run the same command again. If GitHub CLI is missing, the script offers to install [Homebrew](https://brew.sh/) and then `gh`.
4. Complete [GitHub CLI browser sign-in](https://cli.github.com/manual/gh_auth_login) and MFA. Verify the browser account before authorizing. The script checks for an active Keychain-backed login before cloning over HTTPS. If GitHub CLI fell back to a file, stop and resolve the Keychain issue before retrying. The GitHub CLI account is separate from Git author settings and any project-specific API tokens.
5. Review the preview, then approve the installation. By default it sets up Zsh. Append `--all` to include Git, terminal and Zed settings. Apps and additional packages are separate. The installer backs up conflicting files and preserves your project list.

An interrupted run can be repeated. Existing checkouts must be clean and match GitHub main. The script does not pull changes, switch accounts or erase a disk. A fresh HTTPS clone uses GitHub CLI as its credential helper. The browser login authorizes GitHub CLI for your account, which can include access beyond this repository.

### Rehearse a rebuild

Restart, keep the old computer offline and run the following in a new terminal. Append `--all` if you installed every settings group.

```sh
~/dotfiles/bootstrap.zsh --check
```

The check verifies the saved GitHub login, remote read access, checkout revision, selected settings and both interactive Zsh startup modes. It does not install packages or replace files. A changed settings file warrants review, especially after using an editor that writes preferences.

A temporary home tests the installer. A fresh macOS user also exercises account setup, but still shares installed apps and developer tools. For a full rehearsal, use a clean macOS VM or spare Mac. Keep a verified backup, recovery methods and any required enrollment access independent of the target. Verify each required work login, a project command, VPN access and a two-way note edit before retiring any device.

## Manual setup or offline install

Use an authorized GitHub account. Choose one of the following ways to clone into a permanent local folder.

```sh
git clone git@github.com:everwitt7/dotfiles.git ~/dotfiles
# Or over HTTPS with a configured credential helper
git clone https://github.com/everwitt7/dotfiles.git ~/dotfiles
# Or from a transferred bundle
git clone ~/Downloads/dotfiles.bundle ~/dotfiles
```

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

### Other tools

To install optional command-line tools with Homebrew, review [Brewfile](Brewfile) and run `brew bundle --file="$HOME/dotfiles/Brewfile"`. GUI apps and fonts are separate. The WezTerm preset uses Zed Mono. The standalone `./install` command never installs packages.

Keep Git identity and conditional includes in `~/.gitconfig`. Existing settings there take precedence over the shared defaults. Check the author from inside each checkout with `git var GIT_AUTHOR_IDENT` before committing. Store credentials in the approved credential manager, outside these files.

## Update

The Zsh loader points into this checkout. Review incoming changes before updating because they run in your next shell. For a hosted clone, use `git fetch origin`, review `git diff HEAD..origin/main`, then run `git merge --ff-only origin/main`. A bundle is a snapshot. To switch a bundle clone to a hosted repository, run `git remote set-url origin git@github.com:everwitt7/dotfiles.git`.

Git, terminal and Zed files are local copies so tool-written changes stay local. Run the same installer preview to compare those copies after updates. Merge changes you want to keep before replacing them. If this checkout moves, reinstall the loader from the new path.

Run `./test.zsh` to check startup and installation in a temporary home directory.

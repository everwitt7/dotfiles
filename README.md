# Mac dotfiles

A small Zsh setup for macOS. The installer requires the system Zsh and standard Mac command-line tools. It works without Homebrew or any project directories.

## Install on a new Mac

With Git available, clone a trusted copy into a permanent local folder. Use one of these commands.

```sh
git clone <private-repository-url> ~/mac-dotfiles
# Or, from a transferred bundle
git clone ~/Downloads/mac-dotfiles.bundle ~/mac-dotfiles
```

Preview first. Start with Zsh alone or include any combination of optional groups.

```sh
cd ~/mac-dotfiles
./install
./install --apply
```

| Option | Adds |
| --- | --- |
| `--git` | Git aliases and defaults in `~/.config/git/config`, plus global ignores |
| `--terminal` | tmux, WezTerm and Ghostty settings |
| `--zed` | Zed keymap and editor defaults without saved remote connections |
| `--all` | All three groups alongside Zsh |

For example, run `./install --git --terminal` to preview, then repeat with `--apply`. Review any conflicts. One conflict stops the entire install before writing. Use `--backup --apply` to save conflicting originals under a private `~/.dotfiles-backup.*` folder and replace them. Restore any needed local customizations before closing the original terminal. Existing symlinks or redirected parent directories require manual review.

For rollback, copy the original files from the printed backup path back to the same relative paths under your home directory. For example, use `cp -p "$backup/.zshrc" ~/.zshrc` after setting `backup` to that path. Files reported as **Create** had no original. Move them aside if rolling back. Keep backups private.

## What loads

- `~/.zprofile` loads [profile.zsh](zsh/profile.zsh) for login shells. It sets Homebrew and local paths once per shell.
- `~/.zshrc` loads [interactive.zsh](zsh/interactive.zsh) for interactive shells, including non-login terminals. It initializes completion, the Pure prompt when available, and [shortcuts](zsh/aliases.zsh).
- `dots` opens this clone. `src` replaces the current shell with a fresh login shell. Opening a new terminal also works.
- SSH uses the agent provided by the system. Set up keys and project access separately.

To install optional command-line tools with Homebrew, review [Brewfile](Brewfile) and run `brew bundle --file="$HOME/mac-dotfiles/Brewfile"`. GUI apps and fonts are separate. The WezTerm preset uses Zed Mono. The installer never installs packages.

## Machine-specific settings

Use `~/.zprofile.local` for trusted project loaders and local paths. This runs once in either startup mode. For example, adapt this line for each workspace present on this Mac.

```zsh
if [[ -r ~/example/dev/shell/example.zsh ]]; then source ~/example/dev/shell/example.zsh; fi
```

Use `~/.zshrc.local` for machine-specific aliases and interactive hooks such as Conda, opam or an existing Git plugin. Only enable what you need. If a tool appends to a startup file, move that block into the corresponding local file before reinstalling.

Keep Git identity and conditional includes in `~/.gitconfig`. Existing settings there take precedence over the shared defaults. Check the author from inside each checkout with `git var GIT_AUTHOR_IDENT` before committing. Store credentials in the approved credential manager, outside these files.

## Update

The two Zsh startup files are small loaders pointing into this checkout. Review incoming changes before updating because they run in your next shell. For a hosted clone, use `git fetch origin`, review `git diff HEAD..origin/main`, then run `git merge --ff-only origin/main`. A bundle is a snapshot. To switch a bundle clone to a hosted repository, run `git remote set-url origin <private-repository-url>`.

Git, terminal and Zed files are local copies so tool-written changes stay local. Run the same installer preview to compare those copies after updates. Merge changes you want to keep before replacing them. If this checkout moves, reinstall the loaders from the new path.

Run `./test.zsh` to check startup and installation in a temporary home directory.

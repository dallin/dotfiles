# dotfiles

Dallin's Mac setup, managed with [Nix](https://determinate.systems/nix/):
[nix-darwin](https://github.com/nix-darwin/nix-darwin) for the system and Homebrew list,
[Home Manager](https://github.com/nix-community/home-manager) for dotfiles.

## What's where

| Path | What it is |
| --- | --- |
| `flake.nix` / `flake.lock` | Entry point and pinned versions |
| `nix/darwin.nix` | System settings, Touch ID for sudo, Homebrew formulas and casks |
| `nix/home.nix` | Dotfile links and the weekly `db-backup` launchd job |
| `zsh/`, `git/` | The actual `.zshrc`, `.zprofile`, `.gitconfig` (linked into `~`, edit in place) |
| `bin/db-backup` | Backs up DBngin Postgres/MySQL to iCloud, Sundays 3 AM |

## Day to day

```sh
rebuild          # apply changes to any .nix file (alias for darwin-rebuild switch)
dots             # cd ~/.dotfiles
nix flake update # newer nix-darwin / Home Manager, then `rebuild`
sudo darwin-rebuild --rollback  # undo the last rebuild
```

Dotfiles in `zsh/` and `git/` are live links: edit them and commit, no rebuild needed.
Homebrew still installs and upgrades apps; add new ones to `nix/darwin.nix` to keep the list current.
Removing an entry never uninstalls anything (`cleanup = "none"`).

## New Mac

Create the account as `dallin`, open Terminal, and run:

```sh
bash -c "$(curl -fsSL https://raw.githubusercontent.com/dallin/dotfiles/main/install.sh)"
```

It installs Homebrew and Nix, downloads this repo to `~/.dotfiles` (no SSH key needed),
and applies the config. It asks for your password once and can be re-run safely.

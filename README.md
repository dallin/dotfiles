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

1. Install Determinate Nix: `curl -fsSL https://install.determinate.systems/nix | sh -s -- install`
2. Install Homebrew, then `git clone git@github.com:dallin/dotfiles.git ~/.dotfiles`
3. `sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake ~/.dotfiles#dmbp`
   (rename any `/etc` files it complains about to `*.before-nix-darwin`)

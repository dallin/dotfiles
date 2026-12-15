#!/bin/bash
# New-Mac setup. In Terminal on a fresh Mac (account name "dallin"), run:
#   bash -c "$(curl -fsSL https://raw.githubusercontent.com/dallin/dotfiles/main/install.sh)"
# Safe to re-run: each step is skipped if it's already done.
set -euo pipefail

DOTS="$HOME/.dotfiles"
HOST="dmbp"
NIX=/nix/var/nix/profiles/default/bin/nix

say() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }

[ "$(uname -s)" = Darwin ] || { echo "This script is for macOS."; exit 1; }
if [ "$(id -un)" != "dallin" ]; then
  echo "The config expects the macOS account name 'dallin', but this account is '$(id -un)'."
  echo "Either create the account as 'dallin', or change the name in nix/darwin.nix and nix/home.nix."
  exit 1
fi

say "Your Mac password is needed once, for the installers"
sudo -v
while true; do sudo -n true; sleep 50; kill -0 "$$" 2>/dev/null || exit; done &

# 1. Homebrew (its installer also installs Apple's Command Line Tools, which include git)
if [ ! -x /opt/homebrew/bin/brew ]; then
  say "Installing Homebrew"
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"

# 2. Nix
if [ ! -x "$NIX" ]; then
  say "Installing Determinate Nix"
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install --no-confirm
fi

# 3. This repo (over HTTPS: works before any SSH keys or 1Password exist)
if [ ! -d "$DOTS/.git" ]; then
  say "Downloading dotfiles to $DOTS"
  git clone https://github.com/dallin/dotfiles.git "$DOTS"
fi

# 4. nix-darwin won't overwrite these stock files; move them aside like it asks
for f in /etc/zshrc /etc/zshenv /etc/bashrc /etc/pam.d/sudo_local; do
  if [ -f "$f" ] && [ ! -L "$f" ]; then sudo mv "$f" "$f.before-nix-darwin"; fi
done

# 5. Apply everything (Homebrew apps, dotfiles, settings). The first run takes a while.
say "Applying the config"
sudo "$NIX" run nix-darwin/master#darwin-rebuild -- switch --flake "$DOTS#$HOST"

say "All set. Open a new Terminal window."
cat <<'NEXT'
Later, once 1Password is installed and signed in (it holds your SSH key):
  git -C ~/.dotfiles remote set-url origin git@github.com:dallin/dotfiles.git
From then on: `rebuild` applies changes, `dots` opens the repo.
NEXT

# Per-user config (Home Manager): dotfiles and user programs.
{ config, ... }:
let
  # Path to this repo on disk. Used for "out of store" links: the file in ~ points
  # straight at the repo copy, so it stays editable (and tools like Herd that
  # append to ~/.zshrc still work). Edits show up as git changes in ~/.dotfiles.
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";
in
{
  home.username = "Dallin"; # macOS short name is capitalized; home folder is not
  home.homeDirectory = "/Users/dallin";
  home.stateVersion = "25.11"; # set once; don't bump casually

  programs.home-manager.enable = true;

  # Step 1: ~/.zshrc, content unchanged for now.
  home.file.".zshrc".source = link "zsh/zshrc";

  # Step 2: ~/.gitconfig. Editable link, so `git config --global` keeps working
  # (git follows the link and writes into the repo copy).
  home.file.".gitconfig".source = link "git/gitconfig";
}

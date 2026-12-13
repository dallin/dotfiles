# Per-user config (Home Manager): dotfiles and user programs.
# Empty on purpose: files move in here one at a time (.zshrc, then .gitconfig).
{ ... }:
{
  home.username = "Dallin"; # macOS short name is capitalized; home folder is not
  home.homeDirectory = "/Users/dallin";
  home.stateVersion = "25.11"; # set once; don't bump casually

  programs.home-manager.enable = true;
}

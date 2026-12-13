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
  home.username = "Dallin";
  home.homeDirectory = "/Users/Dallin"; # this Mac's folder is spelled /Users/dallin, but macOS ignores case
  home.stateVersion = "25.11"; # set once; don't bump casually

  programs.home-manager.enable = true;

  # Step 1: ~/.zshrc, content unchanged for now.
  home.file.".zshrc".source = link "zsh/zshrc";
  home.file.".zprofile".source = link "zsh/zprofile";

  # Step 2: ~/.gitconfig. Editable link, so `git config --global` keeps working
  # (git follows the link and writes into the repo copy).
  home.file.".gitconfig".source = link "git/gitconfig";

  # Step 3: weekly database backup (was ~/Library/LaunchAgents/com.dallin.db-backup.plist,
  # copied by hand from launchd/). Home Manager now writes and loads the plist.
  launchd.agents.db-backup = {
    enable = true;
    config = {
      Label = "com.dallin.db-backup";
      ProgramArguments = [ "/bin/bash" "${dotfiles}/bin/db-backup" ];
      # Sundays at 03:00. If the Mac is asleep then, launchd runs it on wake.
      StartCalendarInterval = [ { Weekday = 0; Hour = 3; Minute = 0; } ];
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/db-backup.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/db-backup.log";
      ProcessType = "Background";
    };
  };
}

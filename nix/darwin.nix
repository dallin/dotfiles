# System-level config for the Mac (nix-darwin).
{ self, ... }:
{
  # Determinate Nix runs and configures the Nix daemon itself, so nix-darwin must not.
  nix.enable = false;

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.primaryUser = "Dallin";
  users.users.Dallin.home = "/Users/dallin";

  # Records which git commit of this repo built the current system.
  system.configurationRevision = self.rev or self.dirtyRev or null;

  # Set once at first install; don't bump it casually.
  system.stateVersion = 6;

  # Touch ID for sudo (was set by hand in /etc/pam.d/sudo_local; now nix-darwin writes it).
  security.pam.services.sudo_local.touchIdAuth = true;

  # Homebrew stays the installer for these; nix-darwin just keeps the list.
  # cleanup = "none": never uninstall anything that isn't listed here.
  homebrew = {
    enable = true;
    onActivation = {
      cleanup = "none";
      autoUpdate = false;
      upgrade = false;
    };
    brews = [
      "autoconf" "bun" "exiftool" "ffmpeg" "gh" "go" "hugo" "libtool" "mole"
      "node" "pandoc" "poppler" "powershell" "pure" "rust" "tmux"
      "zsh-autosuggestions" "zsh-syntax-highlighting"
    ];
    casks = [
      "1password-cli" "appcleaner" "azure-cli" "bruno" "calibre"
      "claude-code" "dbngin" "etcher" "font-ioskeley-mono-term-nerd-font"
      "font-jetbrains-mono" "font-monaspace" "gnucash" "neo4j-desktop"
    ];
  };
}

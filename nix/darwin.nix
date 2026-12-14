# System-level config for the Mac (nix-darwin).
{ self, lib, ... }:
{
  # Determinate Nix runs and configures the Nix daemon itself, so nix-darwin must not.
  nix.enable = false;

  nixpkgs.hostPlatform = "aarch64-darwin";
  system.primaryUser = "dallin";
  users.users.dallin.home = "/Users/dallin";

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
    taps = [ "govijr/tap" ];
    brews = [
      "autoconf" "bun" "exiftool" "ffmpeg" "gh" "go" "hugo" "libtool" "mole"
      "node" "pandoc" "poppler" "powershell" "pure" "rust" "tmux"
      "zsh-autosuggestions" "zsh-syntax-highlighting" "govijr/tap/terminal-activity"
    ];
    casks = [
      "1password-cli" "appcleaner" "azure-cli" "bruno"
      "claude-code" "dbngin" "etcher" "font-ioskeley-mono-term-nerd-font"
      "font-jetbrains-mono" "font-monaspace" "gnucash" "neo4j-desktop"
    ];
  };

  # Time Machine: skip things that are replaceable (rebuilt by this config, re-downloaded,
  # or already synced to a cloud). Re-applied on every rebuild; adding a path is harmless if
  # it's already excluded. Removing a line here does NOT un-exclude it: use Time Machine
  # settings -> Options (or `sudo tmutil removeexclusion -p PATH`) for that.
  system.activationScripts.postActivation.text = let
    home = "/Users/dallin";
    skip = [
      "/Applications" "/opt/homebrew"                          # reinstalled by Homebrew/App Store
      "${home}/Library/Caches" "${home}/.cache" "${home}/.npm" # caches
      "${home}/.composer/vendor" "${home}/.bun/install"
      "${home}/Library/Developer"                              # Xcode/simulator data
      "${home}/Library/Application Support/Claude/vm_bundles"
      "${home}/Library/Application Support/Microsoft Edge"     # browsers sync to their accounts
      "${home}/Library/Application Support/Dia"
      "${home}/Library/Application Support/Google/Chrome"
      "${home}/Library/Containers/com.apple.BKAgentService"    # Apple Books (iCloud)
      "${home}/Library/Mobile Documents/com~apple~CloudDocs"   # iCloud Drive
      "${home}/Library/CloudStorage/OneDrive-Personal"
    ];
  in ''
    echo "setting Time Machine exclusions..." >&2
    for p in ${lib.concatMapStringsSep " " lib.escapeShellArg skip}; do
      [ -e "$p" ] && /usr/bin/tmutil addexclusion -p "$p" 2>/dev/null || true
    done
  '';

  # Rex puts its `rex` CLI on PATH via $REX_BIN_DIR, but nix-darwin resets PATH
  # at shell start. Put it back in Rex terminals (per Rex docs, automate/cli#nix).
  environment.interactiveShellInit = ''
    if [ -n "$REX_BIN_DIR" ]; then
      export PATH="$REX_BIN_DIR:$PATH"
    fi
  '';
}

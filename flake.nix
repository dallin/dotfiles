{
  description = "Dallin's Mac (dmbp): nix-darwin + Home Manager";

  # Inputs are the other flakes this one depends on. flake.lock pins exact versions.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs"; # use the same nixpkgs everywhere

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { self, nixpkgs, nix-darwin, home-manager, ... }:
    let
      # One Mac = one entry. `user` is the macOS account (short) name, exactly as
      # `id -un` prints it; `home` is the home folder. They usually match, but this
      # Mac's account was renamed to "Dallin" while the folder stayed "/Users/dallin".
      mkMac = { user, home }: nix-darwin.lib.darwinSystem {
        specialArgs = { inherit self user home; };
        modules = [
          ./nix/darwin.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            # If Home Manager would overwrite an existing file, rename it to *.hm-backup first.
            home-manager.backupFileExtension = "hm-backup";
            home-manager.extraSpecialArgs = { inherit user home; };
            home-manager.users.${user} = import ./nix/home.nix;
          }
        ];
      };
    in
    {
      # The name after `darwinConfigurations.` is the Mac's hostname (`scutil --get LocalHostName`);
      # `darwin-rebuild switch --flake ~/.dotfiles` picks the matching entry automatically.
      darwinConfigurations.dmbp = mkMac { user = "Dallin"; home = "/Users/dallin"; };

      # A new Mac set up as "Dallin" from the start would just be:
      # darwinConfigurations.new-mac = mkMac { user = "Dallin"; home = "/Users/Dallin"; };
    };
}

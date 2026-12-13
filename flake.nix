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

  outputs = { self, nixpkgs, nix-darwin, home-manager, ... }: {
    # `darwin-rebuild switch --flake .#dmbp` builds and activates this.
    darwinConfigurations.dmbp = nix-darwin.lib.darwinSystem {
      specialArgs = { inherit self; };
      modules = [
        ./nix/darwin.nix
        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          # If Home Manager would overwrite an existing file, rename it to *.hm-backup first.
          home-manager.backupFileExtension = "hm-backup";
          home-manager.users.dallin = import ./nix/home.nix;
        }
      ];
    };
  };
}

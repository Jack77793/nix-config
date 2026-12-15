{
  description = "Jack77793's NixOS config";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    preservation = {
      url = "github:nix-community/preservation";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    mySecrets = {
      url = "git+ssh://git@github.com/Jack77793/nix-secrets.git?shallow=1";
      flake = false;
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.1.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixpak = {
      url = "github:nixpak/nixpak";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix.url = "github:numtide/treefmt-nix";
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      treefmt-nix,
      ...
    }@inputs:
    let
      eachSystem = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      treefmtEval = eachSystem (
        system: treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} ./treefmt.nix
      );

      mkNixosHost =
        hostPath:
        nixpkgs.lib.nixosSystem {
          specialArgs = inputs;
          modules = [
            ./modules
            hostPath
          ];
        };
    in
    {
      nixosConfigurations = {
        # Minimal LiveCD installer; intentionally skips ./modules.
        Akashi = nixpkgs.lib.nixosSystem {
          specialArgs = inputs;
          modules = [
            ./hosts/akashi
          ];
        };
        Akitsushima = mkNixosHost ./hosts/akitsushima;
        Amagi = mkNixosHost ./hosts/amagi;
        Asanagi = mkNixosHost ./hosts/asanagi;
        Asuka = mkNixosHost ./hosts/asuka;
      };

      darwinConfigurations.Akatsuki = nix-darwin.lib.darwinSystem {
        specialArgs = inputs;
        modules = [
          ./modules
          ./hosts/akatsuki
        ];
      };

      packages = eachSystem (
        system:
        (import ./pkgs).packages {
          inherit nixpkgs system;
        }
      );

      formatter = eachSystem (system: treefmtEval.${system}.config.build.wrapper);
    };
}

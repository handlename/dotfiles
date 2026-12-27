{
  description = "Darwin configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/release-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    mise-src = {
      url = "github:jdx/mise/v2026.12.14";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    darwin = {
      url = "github:lnl7/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # fish plugins
    fish-nix-env = {
      url = "github:lilyball/nix-env.fish";
      flake = false;
    };
    fish-bd = {
      url = "github:0rax/fish-bd/v1.3.3";
      flake = false;
    };
    fish-tide = {
      url = "github:IlanCosman/tide/v5";
      flake = false;
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      home-manager,
      darwin,
      ...
    }:
    let
      system = "aarch64-darwin";
      unstable = import inputs.nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
      overlayUnstable = final: prev: {
        inherit (unstable) gopls;
      };
      overlayMise = final: prev: {
        # mise requires Rust 1.97 or newer, but the default of release-26.05 is 1.95.
        mise = inputs.mise-src.packages.${system}.default.override {
          rustPlatform = prev.rustPackages_1_98.rustPlatform;
        };
      };
      pkgs = import nixpkgs {
        system = system;
        config.allowUnfree = true;
        overlays = [ overlayUnstable overlayMise ];
      };
    in
    {
      homeConfigurations."current" = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgs;
        modules = [
          ./home.nix
        ];
        extraSpecialArgs = {
          inherit inputs;
          username = "handlename";
        };
      };

      homeConfigurations."old" = home-manager.lib.homeManagerConfiguration {
        pkgs = pkgs;
        modules = [
          ./home.nix
        ];
        extraSpecialArgs = {
          inherit inputs;
          username = "nagata-hiroaki";
        };
      };

      darwinConfigurations."current" = darwin.lib.darwinSystem {
        system = system;
        modules = [
          ./configuration.nix
          ./darwin.nix
        ];
        specialArgs = {
          inherit inputs;
          username = "handlename";
        };
      };

      darwinConfigurations."old" = darwin.lib.darwinSystem {
        system = system;
        modules = [
          ./configuration.nix
          ./darwin.nix
        ];
        specialArgs = {
          inherit inputs;
          username = "nagata-hiroaki";
        };
      };
    };
}

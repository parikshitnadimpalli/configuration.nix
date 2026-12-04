{
  description = "Modular NixOS flake for Framework Laptop 13 (Ryzen AI 7 350) with Ryoku desktop, Lanzaboote Secure Boot, and Bazzite-parity tooling";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    # Do NOT override Ryoku's nixpkgs input; Ryoku maintains its own pinned
    # runtime package set for compositor/plugin ABI stability.
    ryoku.url = "github:Ryoku-dev/Ryoku-on-NixOS";
  };

  outputs =
    {
      self,
      nixpkgs,
      nixos-hardware,
      disko,
      lanzaboote,
      nix-flatpak,
      ryoku,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      framework13System = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          # Upstream flake modules
          disko.nixosModules.disko
          lanzaboote.nixosModules.lanzaboote
          nix-flatpak.nixosModules.nix-flatpak
          nixos-hardware.nixosModules.framework-amd-ai-300-series
          ryoku.nixosModules.default

          # Declarative disk layout + modular system layers
          ./disko.nix
          ./modules

          # Minimal host-specific entrypoint
          ./configuration.nix
        ];
      };
    in
    {
      nixosConfigurations = {
        nixos = framework13System;
        framework13 = framework13System;
      };

      # Export individual modules for reuse across future hosts
      nixosModules = {
        default = ./modules;
        core = ./modules/core;
        framework13 = ./modules/hardware/framework13.nix;
        ryoku = ./modules/desktop/ryoku.nix;
        bazzite = ./modules/bazzite;
        bazzite-homebrew = ./modules/bazzite/homebrew.nix;
        bazzite-appimage = ./modules/bazzite/appimage.nix;
        bazzite-flatpak = ./modules/bazzite/flatpak.nix;
        bazzite-gaming = ./modules/bazzite/gaming.nix;
        bazzite-utilities = ./modules/bazzite/utilities.nix;
        virtualisation = ./modules/virtualisation;
        dev = ./modules/dev;
        antigravity = ./modules/dev/antigravity.nix;
      };

      formatter.${system} = pkgs.nixfmt;

      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          nixfmt
          nil
          deadnix
          just
          nh
          sbctl
        ];
      };
    };
}

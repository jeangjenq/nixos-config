{
  description = "jeangjenq's nix flakes.";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "nixpkgs/nixos-26.11";
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-homebrew.url = "github:zhaofengli-wip/nix-homebrew";
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-stable,
      stylix,
      home-manager,
      nix-darwin,
      nix-homebrew,
      ...
    }:
    let
      # ---------- VARIABLES ---------- #
      systemSettings = {
        system = "x86_64-linux";
        hostname = "worf";
        profile = "default";
        wm = "hyprland";
        timezone = "Pacific/Auckland";
        locale = "en_US.UTF-8";
      };
      # user variables
      userSettings = {
        username = "jeangjenq";
        email = "jeangjenq@jeangjenq.com";
        dotfilesDir = "~/.dotfiles"; # absolute path to dotfiles
        term = "kitty";
        monitors = {
          primary = "LG Electronics LG HDR WQHD+ 302NTDV4K290"; # main monitor
          vertical = "Dell Inc. DELL P2416D 3RKPR6BH1C0S"; # secondary monitor
          lapt = "eDP-1"; # laptop monitor
        };
        steamCmd = "gamescope --mangoapp -e -w 3840 -W 3840 -h 1600 -H 1600 -r 120 -f -- steam";
        steamRemote = "gamescope --mangoapp -e -w 2560 -W 2560 -h 1600 -H 1600 -r 90 -- steam";
      };
      # ---------- VARIABLES ---------- #
      # pkgs = nixpkgs.legacyPackages.${systemSettings.system};
      # pkgs-stable = nixpkgs-stable.legacyPackages.${systemSettings.system};
      pkgs = import nixpkgs {
        system = systemSettings.system;
        config = {
          allowUnfree = true;
        };
      };
      pkgs-stable = import nixpkgs-stable {
        system = systemSettings.system;
        config = {
          allowUnfree = true;
        };
      };
    in
    {
      nixosConfigurations = {
        default = nixpkgs.lib.nixosSystem {
          system = systemSettings.system;
          modules = [
            (./. + "/profiles" + ("/" + systemSettings.profile) + "/configuration.nix")
            stylix.nixosModules.stylix
            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.${userSettings.username} = import (
                  ./. + "/profiles" + ("/" + systemSettings.profile) + "/home.nix"
                );
                extraSpecialArgs = {
                  inherit systemSettings;
                  inherit userSettings;
                  inherit pkgs;
                  inherit pkgs-stable;
                };
              };
            }
          ];
          specialArgs = {
            inherit systemSettings;
            inherit userSettings;
            inherit pkgs;
            inherit pkgs-stable;
          };
        };
      };

      darwinConfigurations = {
        default = nix-darwin.lib.darwinSystem {
          system = systemSettings.system;
          modules = [
            (./. + "/profiles" + ("/" + systemSettings.profile) + "/configuration.nix")
            home-manager.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users."${userSettings.username}" = import ./profiles/darwin/home.nix;
                extraSpecialArgs = {
                  inherit systemSettings;
                  inherit userSettings;
                };
              };
            }
            stylix.darwinModules.stylix
            nix-homebrew.darwinModules.nix-homebrew
            {
              nix-homebrew = {
                enable = true;
                # Apple Silicon
                enableRosetta = true;
                user = userSettings.username;
              };
            }
          ];
          specialArgs = {
            inherit systemSettings;
            inherit userSettings;
            inherit pkgs;
            inherit pkgs-stable;
          };
        };
      };
    };
}

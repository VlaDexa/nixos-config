{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    flake-compat.url = "github:edolstra/flake-compat";
    flake-parts.url = "github:hercules-ci/flake-parts";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
    lanzaboote = {
      url = "github:nix-community/lanzaboote";
      inputs.nixpkgs.follows = "nixpkgs";
      # Only used during lanzaboote development
      inputs.pre-commit.follows = "";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pre-commit-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-compat.follows = "flake-compat";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
    nib = {
      url = "github:manic-systems/nib";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        fenix.follows = ""; # Only used for its Zed extension
      };
    };
    nixvim-config = {
      url = "github:VlaDexa/nixvim-config";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nib.follows = "nib";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixvim.follows = "nixvim";
      # Only for dev
      inputs.pre-commit-hooks.follows = "";
    };
    # Temporary patcher until https://github.com/NixOS/nix/issues/3920 is resolved
    nixpkgs-patcher.url = "github:gepbird/nixpkgs-patcher";
    bcachefs-nixpkgs-patch-429126 = {
      url = "https://github.com/NixOS/nixpkgs/pull/429126.patch";
      flake = false;
    };
    hyprland = {
      url = "github:hyprwm/Hyprland";
    };
    hyprshutdown = {
      url = "github:hyprwm/hyprshutdown";
      inputs = {
        nixpkgs.follows = "hyprland/nixpkgs";
        systems.follows = "hyprland/systems";
        aquamarine.follows = "hyprland/aquamarine";
        hyprgraphics.follows = "hyprland/hyprgraphics";
        hyprtoolkit.follows = "hyprland/hyprtoolkit";
        hyprutils.follows = "hyprland/hyprutils";
      };
    };
    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    bore-scheduler = {
      url = "github:firelzrd/bore-scheduler";
      flake = false;
    };
    sable = {
      url = "git+https://git.sable.moe/SableClient/sable-next?ref=release";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    systemd-nix = {
      url = "github:lucperkins/systemd.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs-patch-libgit-fix = {
      url = "https://github.com/NixOS/nixpkgs/pull/606791.patch";
      flake = false;
    };
  };
  outputs =
    {
      bcachefs-nixpkgs-patch-429126,
      disko,
      home-manager,
      hyprshutdown,
      lanzaboote,
      nix-index-database,
      nixos-hardware,
      nixpkgs-patcher,
      nixvim,
      nixvim-config,
      nur,
      plasma-manager,
      pre-commit-hooks,
      sops-nix,
      systemd-nix,
      flake-parts,
      self,
      ...
    }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } (
      { config, ... }:
      {
        systems = [
          "x86_64-linux"
          # "aarch64-linux"
        ];
        imports = [
          flake-parts.flakeModules.modules
          pre-commit-hooks.flakeModule
          home-manager.flakeModules.home-manager
          ./modules
          ./nixosConfigs/workstation
        ];
        flake = {
          nixosConfigurations =
            let
              shared_home_modules = [
                plasma-manager.homeModules.plasma-manager
                sops-nix.homeManagerModules.sops
                {
                  sops.defaultSopsFile = ./secrets.yaml;
                }
                nix-index-database.homeModules.nix-index
                nixvim.homeModules.nixvim
                {
                  programs.nixvim = nixvim-config.modules.config;
                }
                {
                  programs.nixvim.nixpkgs.useGlobalPackages = true;
                }
                config.flake.homeModules.mpv
                config.flake.homeModules.systemd-check
                config.flake.homeModules.vaultwarden
                config.flake.homeModules.vesktop
                config.flake.homeModules.yt-dlp
              ];
              shared_modules = [
                config.flake.modules.nixos.plymouth
                nur.modules.nixos.default
                home-manager.nixosModules.home-manager
                disko.nixosModules.disko
                sops-nix.nixosModules.sops
                systemd-nix.nixosModules.default
                {
                  sops.defaultSopsFile = ./secrets.yaml;
                }
                ./cachix.nix
                {
                  home-manager.useGlobalPkgs = true;
                  home-manager.useUserPackages = true;
                  home-manager.sharedModules = shared_home_modules;
                  home-manager.backupFileExtension = "backup";
                }
                ./nixosConfigs/shared/configuration.nix
                lanzaboote.nixosModules.lanzaboote
                ./secure-boot.nix
                {
                  nixpkgs.overlays = [
                    (final: prev: {
                      hyprshutdown = hyprshutdown.packages.${final.stdenv.hostPlatform.system}.hyprshutdown;
                    })
                  ];
                }
              ];
              vladexa = {
                home-manager.users.vladexa = ./nixosConfigs/shared/home/vladexa.nix;
              };
            in
            {
              nixos = nixpkgs-patcher.lib.nixosSystem {
                specialArgs = inputs;
                nixpkgsPatcher.patches = pkgs: [ bcachefs-nixpkgs-patch-429126 ];
                modules = shared_modules ++ [
                  ./nixosConfigs/laptop
                  nixos-hardware.nixosModules.common-cpu-amd
                  nixos-hardware.nixosModules.common-cpu-amd-pstate
                  nixos-hardware.nixosModules.common-cpu-amd-zenpower
                  nixos-hardware.nixosModules.common-gpu-amd
                  nixos-hardware.nixosModules.common-hidpi
                  nixos-hardware.nixosModules.common-pc-laptop
                  nixos-hardware.nixosModules.common-pc-ssd
                  vladexa
                ];
              };

              workstation = nixpkgs-patcher.lib.nixosSystem {
                specialArgs = inputs;
                modules = shared_modules ++ [
                  # config.flake.modules.nixos.bore
                  # config.flake.modules.nixos.davinci
                  config.flake.modules.nixos.backup
                  config.flake.modules.nixos.dolphin-overlay
                  config.flake.modules.nixos.gaming
                  config.flake.modules.nixos.jackett
                  config.flake.modules.nixos.jellyfin
                  config.flake.modules.nixos.rusticl
                  config.flake.modules.nixos.workstation
                  config.flake.modules.nixos.workstation-hm
                  nixos-hardware.nixosModules.common-cpu-amd
                  nixos-hardware.nixosModules.common-cpu-amd-pstate
                  nixos-hardware.nixosModules.common-cpu-amd-zenpower
                  nixos-hardware.nixosModules.common-gpu-amd
                  nixos-hardware.nixosModules.common-hidpi
                  nixos-hardware.nixosModules.common-pc-ssd
                  vladexa
                ];
              };
            };
        };

        perSystem =
          { pkgs, config, ... }:
          {
            formatter = pkgs.nixfmt-tree;

            pre-commit.check.enable = true;
            pre-commit.settings =
              { pkgs, ... }:
              {
                hooks.nixfmt.enable = true;
                enabledPackages = with pkgs; [ sops ];
              };

            devShells.default = config.pre-commit.devShell;

            packages.nixos-options-doc =
              (pkgs.nixosOptionsDoc { inherit (self.nixosConfigurations.workstation) options; })
              .optionsCommonMark;
          };
      }
    );
}

# vim: ts=2 sw=2 et:

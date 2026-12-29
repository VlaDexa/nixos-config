{
  den,
  inputs,
  lib,
  ...
}:
{
  imports = [ (inputs.den.flakeModules.dendritic or { }) ];

  flake-file.inputs = {
    # Temporary patcher until https://github.com/NixOS/nix/issues/3920 is resolved
    nixpkgs-patcher.url = "github:gepbird/nixpkgs-patcher";
    # Inputs named `nixpkgs-patch-*` are applied to every host
    nixpkgs-patch-libgit-fix = {
      url = "https://github.com/NixOS/nixpkgs/pull/606791.patch";
      flake = false;
    };
  };

  # Users only affect their hosts through `provides.to-hosts`
  den.migrations.user-host-content.acknowledged = true;

  # Gives every NixOS and Home Manager module an `inputs'` argument: inputs for the host's system
  den.default.includes = [ den.batteries.inputs' ];

  den.schema.host =
    { config, lib, ... }:
    {
      options.nixpkgsPatches = lib.mkOption {
        type = lib.types.listOf lib.types.raw;
        default = [ ];
        description = "Patches applied to nixpkgs for this host only.";
      };

      config = {
        includes = [
          den.batteries.hostname
          den.batteries.mutual-provider
        ];

        instantiate =
          args:
          inputs.nixpkgs-patcher.lib.nixosSystem (
            args
            // {
              nixpkgsPatcher = {
                inherit inputs;
                patches = _: config.nixpkgsPatches;
              };
            }
          );
      };
    };

  den.schema.user = {
    classes = lib.mkDefault [ "homeManager" ];
    # Users get the homeManager half of every aspect their host includes
    includes = [ den.batteries.host-aspects ];
  };
}

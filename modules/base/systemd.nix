{ inputs, ... }:
{
  flake-file.inputs.systemd-nix = {
    url = "github:lucperkins/systemd.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.base.nixos.imports = [ inputs.systemd-nix.nixosModules.default ];

  # Home Manager writes its units itself, so systemd.nix only checks them here.
  # NixOS units go through the `systemd-nix` option instead.
  den.aspects.base.homeManager =
    {
      config,
      lib,
      osConfig,
      ...
    }:
    let
      systemdLib = inputs.systemd-nix.lib.forSystemd osConfig.systemd.package;

      # Home Manager leaves out empty lists, while systemd.nix writes them as a reset
      dropEmpty = lib.mapAttrs (
        _: section: if lib.isAttrs section then lib.filterAttrs (_: v: v != [ ]) section else section
      );

      # Checked as drop-ins, since some only extend a unit that a package ships
      check =
        type: name: unit:
        map (error: "${name}.${type}: ${error}")
          (systemdLib.checkDropIn "${name}.${type}" (dropEmpty unit)).errors;

      errors =
        lib.concatMap
          (type: lib.concatLists (lib.mapAttrsToList (check type) config.systemd.user."${type}s"))
          [
            "automount"
            "mount"
            "path"
            "service"
            "slice"
            "socket"
            "target"
            "timer"
          ];
    in
    {
      assertions = map (message: {
        assertion = false;
        inherit message;
      }) errors;
    };
}

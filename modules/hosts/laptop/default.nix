{ den, inputs, ... }:
{
  flake-file.inputs.bcachefs-nixpkgs-patch-429126 = {
    url = "https://github.com/NixOS/nixpkgs/pull/429126.patch";
    flake = false;
  };

  den.hosts.x86_64-linux.laptop = {
    hostName = "nixos";
    # `nh` and `nixos-rebuild` look configurations up by hostname
    intoAttr = [
      "nixosConfigurations"
      "nixos"
    ];
    nixpkgsPatches = [ inputs.bcachefs-nixpkgs-patch-429126 ];
    users.vladexa = { };
  };

  den.aspects.laptop = {
    includes = with den.aspects; [
      base
      amd
    ];

    nixos.imports = [ inputs.nixos-hardware.nixosModules.common-pc-laptop ];
  };
}

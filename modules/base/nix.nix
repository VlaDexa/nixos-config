{
  flake-file.inputs.nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";

  den.aspects.base.nixos = {
    nix = {
      settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
      settings.trusted-users = [ "@wheel" ];

      channel.enable = false;
    };
    nixpkgs.overlays = [
      (_: prev: {
        openldap = prev.openldap.overrideAttrs {
          doCheck = !prev.stdenv.hostPlatform.isi686;
        };
      })
    ];
    nixpkgs.config.allowUnfree = true;
  };
}

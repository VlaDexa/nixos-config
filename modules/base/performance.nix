{
  den.aspects.base.nixos = { pkgs, ... }: {
    systemd.oomd = {
      enable = true;
      enableRootSlice = true;
      enableUserSlices = true;
    };

    services = {
      ananicy = {
        enable = true;
        rulesProvider = pkgs.ananicy-rules-cachyos;
        package = pkgs.ananicy-cpp;
      };

      power-profiles-daemon.enable = true;
    };
  };
}

{
  den.aspects.base.nixos = { pkgs, ... }: {
    services = {
      printing = {
        enable = true;
        drivers = [ pkgs.brlaser ];
      };
      samba.enable = true;
    };
  };
}

{
  den.aspects.base.nixos = { lib, pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      curl
      git
      (lib.hiPrio uutils-coreutils-noprefix)
    ];

    # The daemon itself is started by home-manager's services.kdeconnect
    programs.kdeconnect.openFirewall = true;
  };
}

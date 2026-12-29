{
  den.aspects.base.nixos = { lib, pkgs, ... }: {
    services = {
      # Enable the OpenSSH daemon.
      openssh = {
        enable = true;
        ports = [ 5566 ];
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
          AllowUsers = [ "vladexa" ];
        };
      };
    };
    programs = {
      ssh = {
        startAgent = true;
        enableAskPassword = true;
        hosts = {
          "vpn.vladexa.xyz" = {
            order = 100;
            Port = 5555;
          };
          "ssh-vps.vladexa.xyz" = {
            order = 200;
            ProxyCommand = "${lib.getExe pkgs.cloudflared} access ssh --hostname %h";
          };
        };
      };

      gnupg.agent.enable = true;
    };
  };
}

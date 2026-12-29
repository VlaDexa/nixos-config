{
  flake.modules.nixos.jackett =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      mkProxy = systemd: name: port: backendPort: {
        "${name}-proxy.service" = {
          Unit = {
            Description = "Socket proxy for ${name}";
            Requires = [
              "${name}.service"
              "${name}-proxy.socket"
            ];
            After = [
              "${name}.service"
              "${name}-proxy.socket"
            ];
          };
          Service = {
            Type = "notify";
            TimeoutStartSec = "180s";

            # Wait for the backend to begin listening.
            ExecStartPre = systemd.script {
              inherit pkgs;
              name = "wait-for-${name}";
              runtimeInputs = [ pkgs.netcat-openbsd ];
              text = ''
                for ((i = 0; i < 120; i++)); do
                  if nc -z -w 1 127.0.0.1 ${toString backendPort}; then
                    exit 0
                  fi
                  sleep 1
                done
                exit 1
              '';
            };

            ExecStart = systemd.exec [
              "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd"
              "--exit-idle-time=5min"
              "127.0.0.1:${toString backendPort}"
            ];
          };
        };

        "${name}-proxy.socket" = {
          Socket.ListenStream = "127.0.0.1:${toString port}";
          Install.WantedBy = "sockets.target";
        };
      };
    in
    {
      services.jackett = {
        enable = true;
        port = 19117;
        openFirewall = false;
      };

      services.flaresolverr = {
        enable = true;
        port = 18191;
        openFirewall = false;
      };

      systemd.services = {
        jackett = {
          wantedBy = lib.mkForce [ ];
          unitConfig.StopWhenUnneeded = true;
        };

        flaresolverr = {
          wantedBy = lib.mkForce [ ];
          unitConfig.StopWhenUnneeded = true;
          environment.HOST = "127.0.0.1";
        };
      };

      systemd-nix =
        { systemd, ... }:
        {
          units =
            mkProxy systemd "jackett" 9117 config.services.jackett.port
            // mkProxy systemd "flaresolverr" 8191 config.services.flaresolverr.port;
        };
    };
}

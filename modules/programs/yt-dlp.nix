{
  den.aspects.base.homeManager =
    {
      lib,
      pkgs,
      config,
      ...
    }:
    {
      config = lib.mkIf config.programs.yt-dlp.enable {
        # assertions = [
        #   {
        #     assertion =
        #       pkgs.nur.repos.vladexa.bgutil-ytdlp-pot-provider.server.version
        #       == pkgs.python313Packages.bgutil-ytdlp-pot-provider.version;
        #     message = "bgutil-ytdlp-pot-provider server and python package versions must match.";
        #   }
        # ];

        programs.yt-dlp.settings = {
          sponsorblock-remove = "sponsor";
          cookies-from-browser = "firefox";
          mark-watched = true;
          embed-metadata = true;
          embed-thumbnail = true;
          concurrent-fragments = 4;
        };

        xdg.configFile."yt-dlp/plugins/bgutil-ytdlp-pot-provider/yt_dlp_plugins".source =
          "${pkgs.nur.repos.vladexa.bgutil-ytdlp-pot-provider.plugin}/lib/python3.13/site-packages/yt_dlp_plugins";

        systemd.user.services.bgutil-ytdlp-pot-provider-server = {
          Unit = {
            After = [ "network-online.target" ];
            PartOf = [ "graphical-session.target" ];
            Description = pkgs.nur.repos.vladexa.bgutil-ytdlp-pot-provider.server.meta.description;
          };
          Service = {
            ExecStart = lib.getExe (
              pkgs.nur.repos.vladexa.bgutil-ytdlp-pot-provider.server.override { withBun = true; }
            );
            NoNewPrivileges = true;
            NonBlocking = true;
            PrivateDevices = true;
            ProtectClock = true;
            ProtectControlGroups = true;
            ProtectHome = true;
            ProtectHostname = true;
            ProtectKernelLogs = true;
            ProtectKernelModules = true;
            ProtectKernelTunables = true;
            ProtectSystem = "strict";
            Restart = "always";
            RestrictAddressFamilies = [
              "AF_INET"
              "AF_INET6"
            ];
            RestrictNamespaces = true;
            RestrictRealtime = true;
          };
          Install.WantedBy = [ "graphical-session.target" ];
        };
      };
    };
}

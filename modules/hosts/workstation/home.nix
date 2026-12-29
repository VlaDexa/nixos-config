{
  den.aspects.workstation.homeManager =
    {
      config,
      lib,
      pkgs,
      osConfig,
      ...
    }:
    {
      home.packages = with pkgs; [
        qbittorrent
        android-tools

        libreoffice-stable

        kdePackages.kimageformats # For jxl support in Gwenview
        ffmpeg-full
        runapp

        josm
      ];

      # After the ones in users/vladexa, so Okular and Neovim stay the defaults for what they open
      xdg.mimeApps.defaultApplicationPackages = lib.mkAfter [ pkgs.libreoffice-stable ];

      programs = {
        chromium.extensions = [
          "dnhpnfgdlenaccegplpojghhmaamnnfp" # Augmented Steam
          "ijcpiojgefnkmcadacmacogglhjdjphj" # Shinigami Eyes
          "mcmmldkegalnagpcokhkppcpjecfcfje" # Ukranian gamedev indicator
          "fcoeoabgfenejglbffodgkkbkcdhcgfn" # Claude
        ];

        firefox.profiles.vladexa.extensions.packages = [
          pkgs.nur.repos.rycee.firefox-addons.augmented-steam
          pkgs.nur.repos.rycee.firefox-addons.shinigami-eyes
        ];

        obs-studio = {
          enable = true;
          plugins = with pkgs.obs-studio-plugins; [
            obs-pipewire-audio-capture
            obs-vkcapture
            wlrobs
          ];
        };

        vesktop.enable = true;

        yt-dlp.enable = true;
      };

      services = {
        easyeffects.enable = true && osConfig.programs.dconf.enable;

        jellyfin-mpv-shim.enable = true;
      };

      home.sessionVariables = {
        OBS_VKCAPTURE = 1;
        PROTON_ENABLE_HDR = 1;
        PROTON_ENABLE_WAYLAND = 1;

        TERMINAL = lib.optionalString config.programs.kitty.enable "kitty";
      };
    };
}

{
  den.aspects.vladexa.homeManager =
    {
      config,
      lib,
      osConfig,
      pkgs,
      ...
    }:
    let
      defaultMimePackages = with pkgs; [
        kdePackages.dolphin
        kdePackages.gwenview
        kdePackages.okular
        kdePackages.ark
        zoom-us
      ];
    in
    {
      home.packages =
        with pkgs;
        [
          hydra-check
          cachix
          nixfmt

          bat
          file
          imagemagick # For kitty image preview
          jq
          killall
          tree

          spotify

          wl-clipboard

          devenv

          telegram-desktop
          fd
          ripgrep

          # For Dolphin
          kdePackages.qtsvg # Icons
          kdePackages.kio # needed since 25.11
          kdePackages.kio-fuse # to mount remote filesystems via FUSE
          kdePackages.kio-extras # extra protocols support (sftp, fish and more)
          kdePackages.ffmpegthumbs # video thumbnails

          # Spellcheck
          hunspell
          hunspellDicts.ru_RU
          hunspellDicts.en_US
        ]
        ++ defaultMimePackages
        ++ lib.optionals osConfig.services.desktopManager.plasma6.enable [
          # KDE Virtual Desktop
          kdePackages.krfb
          kdePackages.krdc

          #KDE Theme
          nur.repos.shadowrz.klassy-qt6
        ];

      xdg = {
        enable = true;
        mimeApps = {
          enable = true;
          defaultApplicationPackages =
            lib.optional config.programs.nixvim.enable config.programs.nixvim.package
            ++ lib.optional config.programs.mpv.enable config.programs.mpv.package
            ++ [ pkgs.kdePackages.dolphin ]
            ++ defaultMimePackages
            ++ lib.optional config.programs.chromium.enable config.programs.chromium.package
            ++ lib.optional config.programs.kitty.enable config.programs.kitty.package;
        };
      };

      fonts.fontconfig.enable = true;
    };
}

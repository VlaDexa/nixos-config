{
  den.aspects.base.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      services = {
        desktopManager.plasma6.enable = lib.mkDefault true;
        displayManager = {
          sddm = {
            enable = lib.mkDefault true;
            wayland.enable = lib.mkDefault true;
            autoNumlock = lib.mkDefault true;
            theme = lib.mkForce "sddm-astronaut-theme";
          };
          enable = lib.mkDefault true;
          defaultSession = lib.mkDefault "plasma";
        };
      };

      # xdg.icons.fallbackCursorThemes = [ "breeze_cursors" ];

      environment.plasma6.excludePackages = with pkgs.kdePackages; [
        plasma-browser-integration
        konsole
        kate
        oxygen
      ];

      environment.systemPackages =
        with pkgs;
        (lib.optionals config.services.desktopManager.plasma6.enable [ kdePackages.sddm-kcm ])
        ++ (lib.optionals
          (
            config.services.displayManager.sddm.enable
            && (config.services.displayManager.sddm.theme == "sddm-astronaut-theme")
          )
          [
            sddm-astronaut
            kdePackages.qtmultimedia
          ]
        );

      environment.sessionVariables.NIXOS_OZONE_WL = "1";
    };
}

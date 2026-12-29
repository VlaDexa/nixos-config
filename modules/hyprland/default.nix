{
  flake-file.inputs = {
    hyprland.url = "github:hyprwm/Hyprland";
    hyprshutdown = {
      url = "github:hyprwm/hyprshutdown";
      inputs = {
        nixpkgs.follows = "hyprland/nixpkgs";
        systems.follows = "hyprland/systems";
        aquamarine.follows = "hyprland/aquamarine";
        hyprgraphics.follows = "hyprland/hyprgraphics";
        hyprtoolkit.follows = "hyprland/hyprtoolkit";
        hyprutils.follows = "hyprland/hyprutils";
      };
    };
  };

  den.aspects.hyprland.nixos =
    {
      config,
      inputs',
      pkgs,
      ...
    }:
    {
      nixpkgs.overlays = [
        (final: prev: {
          hyprshutdown = inputs'.hyprshutdown.packages.hyprshutdown;
        })
        (final: prev: {
          grimblast = prev.grimblast.override { hyprland = config.programs.hyprland.package; };
        })
      ];

      programs.hyprland = {
        enable = true;
        xwayland.enable = true;
        # set the flake package
        package = inputs'.hyprland.packages.hyprland;
        # make sure to also set the portal package, so that they are in sync
        portalPackage = inputs'.hyprland.packages.xdg-desktop-portal-hyprland;
        withUWSM = true;
      };

      qt = {
        enable = true;
        style = "adwaita-dark";
        platformTheme = "gnome";
      };

      xdg.portal.config.common.default = "hyprland";

      programs.hyprlock.enable = true;

      security.pam.services.ly.kwallet.enable = true;
      services.dbus.packages = [ pkgs.kdePackages.kwallet ];
    };

  den.aspects.hyprland.homeManager = {
    wayland.windowManager.hyprland = {
      enable = true;
      package = null; # NixOS
      portalPackage = null;
      # plugins = with pkgs.hyprlandPlugins; [
      #   hyprlock
      # ];
    };
    wayland.systemd.target = "hyprland-session.target";

    programs.wofi.enable = true;
  };
}

{
  den.aspects.workstation.homeManager = {
    wayland.windowManager.hyprland.settings.monitor = [
      {
        output = "DP-2";
        mode = "2560x1440@180";
        cm = "hdr";
        sdrbrightness = 1.2;
        sdrsaturation = 1.1;
        bitdepth = 10;
        vrr = 2;
        sdr_eotf = "gamma22force";
        max_luminance = 1000;
        sdr_max_luminance = 203;
      }
      {
        output = "HDMI-A-1";
        mode = "2560x1440@144";
        position = "auto-right";
        bitdepth = 10;
        vrr = 2;
        sdr_eotf = "gamma22force";
      }
    ];
  };
}

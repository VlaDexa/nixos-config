{
  den.aspects.base.nixos = { lib, ... }: {
    location.provider = "geoclue2";
    services = {
      geoclue2 = {
        enable = true;
        enableWifi = lib.mkDefault true;
      };

      # Enable sound.
      # hardware.pulseaudio.enable = true;
      # OR
      pipewire = {
        enable = true;
        pulse.enable = true;
      };

      fwupd.enable = true;

      dbus.implementation = "broker";

      # clamav = {
      #   updater.enable = true;
      #   daemon.enable = true;
      #   scanner.enable = true;
      # };

      kmscon = {
        enable = true;
        config.hwaccel = true;
      };

      gvfs.enable = true; # MTP (phone) files
    };

    hardware.bluetooth.enable = true;
  };
}

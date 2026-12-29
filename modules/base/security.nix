{
  den.aspects.base.nixos = {
    security = {
      sudo.enable = false;
      sudo-rs = {
        enable = true;
        execWheelOnly = true;
      };
      rtkit.enable = true;
    };
  };
}

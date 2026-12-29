{
  den.aspects.base.nixos = { pkgs, ... }: {
    fonts.enableDefaultPackages = true;
    fonts.packages = with pkgs; [
      noto-fonts
      noto-fonts-cjk-sans
      vista-fonts
      liberation_ttf
    ];
  };
}

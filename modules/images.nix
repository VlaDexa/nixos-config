{
  den.aspects.images.homeManager = { pkgs, ... }: {
    home.packages = with pkgs; [
      digikam
      darktable
      hdrmerge
    ];
  };
}

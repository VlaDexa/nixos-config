{ den, ... }:
{
  den.aspects.davinci = {
    includes = [ den.aspects.rusticl ];

    nixos =
      { pkgs, ... }:
      {
        environment.systemPackages = [ pkgs.davinci-resolve ];
      };
  };
}

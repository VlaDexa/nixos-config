{ inputs, ... }:
{
  perSystem =
    { pkgs, ... }:
    {
      packages.nixos-options-doc =
        (pkgs.nixosOptionsDoc { inherit (inputs.self.nixosConfigurations.workstation) options; })
        .optionsCommonMark;
    };
}

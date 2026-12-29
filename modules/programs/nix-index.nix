{ inputs, ... }:
{
  flake-file.inputs.nix-index-database = {
    url = "github:nix-community/nix-index-database";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.base.homeManager = {
    imports = [ inputs.nix-index-database.homeModules.nix-index ];

    programs = {
      command-not-found.enable = false;
      nix-index.enable = true;
      nix-index-database.comma.enable = true;
    };
  };
}

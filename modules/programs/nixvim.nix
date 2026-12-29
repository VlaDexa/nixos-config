{ inputs, ... }:
{
  flake-file.inputs = {
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
    nixvim-config = {
      url = "github:VlaDexa/nixvim-config";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixvim.follows = "nixvim";
      # Only for dev
      inputs.pre-commit-hooks.follows = "";
    };
  };

  den.aspects.base.homeManager = {
    imports = [
      inputs.nixvim.homeModules.nixvim
      { programs.nixvim = inputs.nixvim-config.modules.config; }
    ];

    programs.nixvim = {
      enable = true;
      defaultEditor = true;
      nixpkgs.useGlobalPackages = true;
    };
  };
}

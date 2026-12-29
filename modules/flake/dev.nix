{ inputs, ... }:
{
  imports = [ (inputs.pre-commit-hooks.flakeModule or { }) ];

  flake-file.inputs = {
    flake-compat.url = "github:edolstra/flake-compat";
    pre-commit-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-compat.follows = "flake-compat";
    };
  };

  perSystem =
    { pkgs, config, ... }:
    {
      formatter = pkgs.nixfmt-tree;

      pre-commit.check.enable = true;
      pre-commit.settings =
        { pkgs, ... }:
        {
          hooks.nixfmt.enable = true;
          enabledPackages = with pkgs; [ sops ];
        };

      devShells.default = config.pre-commit.devShell;
    };
}

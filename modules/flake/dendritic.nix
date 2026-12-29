{ inputs, ... }:
{
  # Every file in this directory is a flake-parts module and is imported automatically,
  # unless its path contains `/_`. Inputs are declared next to the code that uses them:
  # run `nix run .#write-flake` after changing any `flake-file.inputs`.
  imports = [ (inputs.flake-file.flakeModules.dendritic or { }) ];

  flake-file.inputs.flake-file.url = "github:denful/flake-file";

  systems = [
    "x86_64-linux"
    # "aarch64-linux"
  ];
}

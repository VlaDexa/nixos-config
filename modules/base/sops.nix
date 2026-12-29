{ inputs, ... }:
let
  sops = {
    defaultSopsFile = ../../secrets.yaml;
    age.keyFile = "/var/lib/sops-nix/key.txt";
  };
in
{
  flake-file.inputs.sops-nix = {
    url = "github:Mic92/sops-nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.base = {
    nixos = {
      imports = [ inputs.sops-nix.nixosModules.sops ];
      inherit sops;
    };
    homeManager = {
      imports = [ inputs.sops-nix.homeManagerModules.sops ];
      inherit sops;
    };
  };
}

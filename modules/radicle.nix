{
  flake.modules.nixos.radicle = { config, ... }: {
    sops.secrets.radicle_private_key = {
      path = "/run/credstore/dev.radicle.node.secret";
      restartUnits = [ "radicle-node.service" ];
    };
    sops.secrets.radicle_passphrase = {
      path = "/run/credstore/dev.radicle.node.passphrase";
      restartUnits = [ "radicle-node.service" ];
    };

    services.radicle = {
      enable = true;
      # httpd = {
      #   enable = true;
      #   listenAddress = "0.0.0.0";
      #   listenPort = 8090;
      #   nginx = {
      #     serverAliases = [
      #       "radicle.vladexa.xyz"
      #     ];
      #     enableACME = true;
      #     kTLS = true;
      #   };
      # };
      node.openFirewall = true;
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJUMW9Yb3RbF6fA7W8/Bp10ncdZ5P+HeOJbON4e3JV0l";
      settings = {
        node = {
          alias = "radicle.vladexa.xyz";
          relay = "always";
          seedingPolicy = {
            default = "block";
            # scope = "all";
            repositories = {
              "rad:z3StaJpzQNGhhkPfhCtRxSmNZZpu9" = "all";
              "rad:z3gqcJUoA1n9HaHKufZs5FCSGazv5" = "all";
            };
          };
        };
      };
    };

    nixpkgs.config.permittedInsecurePackages = [
      "radicle-node-1.10.3"
    ];
  };
}

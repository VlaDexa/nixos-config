{ den, ... }:
{
  den.aspects.vladexa = {
    includes = [
      den.batteries.define-user
      (den.batteries.user-shell "fish")
    ];

    # Lands in `users.users.vladexa` on every host the user is declared on
    user = { config, ... }: {
      extraGroups = [
        "video"
        "docker"
        "wheel" # Enable ‘sudo’ for the user.
      ];
      hashedPasswordFile = config.sops.secrets.password.path;
    };

    provides.to-hosts.nixos = {
      sops.secrets.password.neededForUsers = true;
      users.users.root.initialHashedPassword = "";
    };

    homeManager = {
      programs = {
        ssh = {
          enable = true;
          matchBlocks."*".compression = true;
        };

        nh = {
          enable = true;
          clean = {
            enable = true;
            extraArgs = "--keep 3";
          };
          flake = "github:VlaDexa/nixos-config";
        };

        bitwarden = {
          enable = true;

          selfHostedUrl = "https://vaultwarden.vladexa.xyz";
          email = "vgrechannik@gmail.com";
        };

        mpv.enable = true;
      };

      services.kdeconnect.enable = true;

      home.sessionVariables.SSH_ASKPASS_REQUIRE = "prefer";

      xdg.configFile."nixpkgs/config.nix".text = ''
        {
          allowUnfree = true;
        }
      '';

      home.stateVersion = "25.11";
    };
  };
}

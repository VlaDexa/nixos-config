{
  den.aspects.vladexa.homeManager = { config, ... }: {
    sops = {
      secrets.ssh_key = { };
      secrets.github_pat = { };
      templates."github-token-nix.conf".content = ''
        access-tokens = github.com=${config.sops.placeholder.github_pat}
      '';
    };

    nix.extraOptions = ''
      !include ${config.sops.templates."github-token-nix.conf".path}
    '';

    programs = {
      git = {
        enable = true;
        settings = {
          user = {
            name = "Vladislav Grechannik";
            email = "vgrechannik@gmail.com";
          };
          rerere.enabled = true;
        };
        signing = {
          key = config.sops.secrets.ssh_key.path;
          format = "ssh";
          signByDefault = true;
        };
        ignores = [
          "devenv.yaml"
          "devenv.nix"
          "devenv.lock"
          ".devenv.flake.nix"
          ".devenv"
          ".pre-commit-config.yaml"
          ".direnv/"
        ];
      };

      gh = {
        enable = true;
        settings.git_protocol = "ssh";
        hosts."github.com".user = "VlaDexa";
      };

      gpg.enable = true;
    };
  };
}

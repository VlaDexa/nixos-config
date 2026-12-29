{
  den.aspects.vladexa.homeManager = { lib, pkgs, ... }: {
    programs = {
      kitty = {
        enable = true;
        settings.shell = lib.getExe pkgs.fish;
        font = {
          package = pkgs.nerd-fonts.fira-code;
          name = "Fira Code";
        };
        keybindings = {
          "kitty_mod+t" = "new_tab_with_cwd";
        };
        enableGitIntegration = true;
      };

      direnv = {
        enable = true;
        nix-direnv.enable = true;
      };
    };
  };
}

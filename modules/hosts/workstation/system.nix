{
  den.aspects.workstation.nixos =
    {
      config,
      pkgs,
      ...
    }:
    {
      system.stateVersion = "26.11";

      system.etc.overlay.enable = true;
      # services.userborn.enable = true;
      # system.nixos-init.enable = true; # Rust based init system or something

      networking = {
        networkmanager.enable = false;
        useNetworkd = true;
      };

      boot.plymouth.enable = true; # Doesn't work with bcachefs encryption

      # THP always is faster
      # https://www.phoronix.com/review/thp-madvise-always
      boot.kernel.sysfs = {
        kernel.mm.transparent_hugepage = {
          enabled = "always";
          defrag = "defer";
          shmem_enabled = "within_size";
        };
      };

      # For easyeffects
      programs.dconf.enable = true;
      programs.nix-ld.enable = true;
      programs.nix-ld.libraries = with pkgs; [
        # For josm's urban3d plugin
        stdenv.cc.cc
        pkgs.libGL
        pkgs.jogl
      ];
      programs.gpu-screen-recorder.enable = true;

      services.mullvad-vpn = {
        enable = true;
        enableExcludeWrapper = false;
        gui.enable = true;
      };

      # Disable all the plasma stuff
      services = {
        desktopManager.plasma6.enable = false;
        displayManager.defaultSession = "hyprland";
        displayManager.ly = {
          enable = true;
          x11Support = false;
          settings = {
            animation = "colormix";
            bigclock = "en";
            bigclock_seconds = true;
            numlock = true;
          };
        };

        displayManager.sddm.enable = false;

        lact.enable = true;

        peertube-runner = {
          # enable = true;
          instancesToRegister.vladexa = {
            url = "https://peertube.vladexa.xyz";
            runnerName = "workstation";
            registrationTokenFile = config.sops.secrets.peertube-runner-token.path;
          };
        };

        jellyfin.user = "vladexa";
      };

      hardware = {
        amdgpu.overdrive.enable = true;
        amdgpu.zluda.enable = true;
        graphics.extraPackages = with pkgs; [
          amf
        ];
      };

      security.tpm2 = {
        enable = true;
        pkcs11.enable = true;
        abrmd.enable = true;
      };

      fonts.packages = [
        (pkgs.google-fonts.override {
          fonts = [
            "Saira Condensed"
            "MuseoModerno"
          ];
        })
      ];

      nixpkgs.config.chromium.enableWideVine = true;
    };

  # Added to the vladexa account on this host only
  den.aspects.workstation.vladexa.user = { config, ... }: {
    extraGroups = [
      "adbusers"
      "podman"
      config.security.tpm2.tssGroup
    ];
    subUidRanges = [
      {
        count = 65534;
        startUid = 100001;
      }
    ];
    subGidRanges = [
      {
        count = 65534;
        startGid = 100001;
      }
    ];
  };
}

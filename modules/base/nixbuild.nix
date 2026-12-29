{
  den.aspects.base.nixos =
    { config, ... }:
    {
      sops.secrets.nixpkgs_key = {
        group = "users";
        mode = "0400";
      };

      programs.ssh.hosts."eu.nixbuild.net" = {
        order = 300;
        PubkeyAcceptedKeyTypes = "ssh-ed25519";
        ServerAliveInterval = 60;
        IPQoS = "throughput";
        IdentityFile = config.sops.secrets.nixpkgs_key.path;
      };

      programs.ssh.knownHosts = {
        nixbuild = {
          hostNames = [ "eu.nixbuild.net" ];
          publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPIQCZc54poJ8vqawd8TraNryQeJnvH1eLpIDgbiqymM";
        };
      };

      nix = {
        # Opt-in only: /etc/nix/machines is still generated, but not used by default.
        # Enable per command with `--builders @/etc/nix/machines`.
        distributedBuilds = false;
        settings.builders-use-substitutes = true;
        buildMachines = [
          {
            hostName = "eu.nixbuild.net";
            system = "x86_64-linux";
            maxJobs = 100;
            supportedFeatures = [
              "benchmark"
              "big-parallel"
            ];
          }
        ];
      };
    };
}

{
  flake.modules.nixos.backup =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      backupMount = "/mnt/Backup";
      vpsStaging = "/var/lib/vps-backup";
      home = "/home/vladexa";
      # borg strips the leading slash from paths before matching patterns
      h = "home/vladexa";

      # Build output and junk inside projects
      codePatterns = [
        "! sh:${h}/**/node_modules"
        "! sh:${h}/**/.direnv"
        "! sh:${h}/Code/**/target"
        "! sh:${h}/Code/**/.gradle"
        "! sh:${h}/Code/**/.dart_tool"
        "! sh:${h}/Code/**/.venv"
        "! sh:${h}/Code/**/venv"
        "! sh:${h}/Code/**/.svelte-kit"
        "! sh:${h}/Code/**/build"
        "! sh:${h}/Code/**/.lake"
        "! sh:${h}/Code/**/holepunch.txt"
      ];

      # Both jobs share one repo, so the daily code archives dedup against the weekly full ones.
      # Each job only prunes archives with its own name prefix (workstation-code-*, workstation-full-*).
      common = {
        # Existing repo from 2025 at the root of the disk; old archives keep their names and are never pruned
        repo = backupMount;
        # The disk is mounted with nofail: don't let tmpfiles create the repo dir on the root fs
        removableDevice = true;
        encryption = {
          mode = "repokey-blake2";
          passCommand = "cat ${config.sops.secrets.borg-passphrase.path}";
        };
        compression = "auto,zstd";
        persistentTimer = true;
        # Files vanishing mid-backup (browser profiles, etc.) shouldn't fail the whole run
        failOnWarnings = false;
        # Both timers can fire together after boot; wait for the other job's repo lock
        extraArgs = [
          "--lock-wait"
          "21600"
        ];
        extraCreateArgs = [
          "--exclude-caches"
          "--one-file-system"
        ];
        preHook = ''
          if ! ${pkgs.util-linux}/bin/mountpoint -q ${backupMount}; then
            echo "${backupMount} is not mounted, skipping backup" >&2
            exit 1
          fi
        '';
      };
    in
    {
      sops.secrets.borg-passphrase = { };

      services.borgbackup.jobs.code = common // {
        startAt = "daily";
        paths = [ "${home}/Code" ];
        patterns = codePatterns;
        prune.keep.daily = 7;
      };

      # Databases of the VPS (vps-nixos/backup.nix makes the snapshots), without the media in R2.
      # The local copy in vpsStaging keeps the daily transfers small.
      services.borgbackup.jobs.vps = common // {
        inhibitsSleep = true;
        startAt = "daily";
        paths = [ vpsStaging ];
        readWritePaths = [ vpsStaging ];
        preHook = common.preHook + ''
          vps=root@ssh-vps.vladexa.xyz
          export RSYNC_RSH="ssh -o BatchMode=yes -o ConnectTimeout=30 -o ServerAliveInterval=30 -o ServerAliveCountMax=4 -o IdentitiesOnly=yes -i ${home}/.ssh/id_ed25519 -o StrictHostKeyChecking=yes -o UserKnownHostsFile=${home}/.ssh/known_hosts"
          $RSYNC_RSH $vps vps-backup prepare
          fetch() {
            ${lib.getExe pkgs.rsync} -a --numeric-ids --delete "$vps:$1/" "${vpsStaging}/$2/"
          }
          fetch /var/backup/vaultwarden vaultwarden
          fetch /var/lib/tuwunel/checkpoint-backup tuwunel
          $RSYNC_RSH $vps vps-backup cleanup

          bridge="${vpsStaging}/mautrix-telegram"
          mkdir -p "$bridge"
          ${lib.getExe pkgs.rsync} -a --numeric-ids "$vps:/var/lib/mautrix-telegram/config.json" "$vps:/var/lib/mautrix-telegram/telegram-registration.yaml" "$bridge/"
          # Restore with: sqlite3 mautrix-telegram.db < mautrix-telegram.sql
          $RSYNC_RSH -C $vps vps-backup dump-bridge > "$bridge/mautrix-telegram.sql.tmp"
          if [[ $(tail -n 1 "$bridge/mautrix-telegram.sql.tmp") != "COMMIT;" ]]; then
            echo "The bridge database dump is incomplete" >&2
            exit 1
          fi
          mv "$bridge/mautrix-telegram.sql.tmp" "$bridge/mautrix-telegram.sql"
        '';
        prune.keep = {
          daily = 7;
          weekly = 4;
          monthly = 6;
        };
      };

      # Persistent timers fire right after boot, before the network is up
      systemd-nix.dropIns."borgbackup-job-vps.service".retry = {
        Unit = {
          Wants = "network-online.target";
          After = "network-online.target";
          # After waking from sleep the network can take a moment: up to 6 tries, 10 minutes apart
          StartLimitIntervalSec = 3 * 60 * 60;
          StartLimitBurst = 6;
        };
        Service = {
          Restart = "on-failure";
          RestartSec = "10min";
        };
      };

      # Holds password vaults and chat databases: root only
      systemd.tmpfiles.settings."10-vps-backup".${vpsStaging}.d = {
        user = "root";
        group = "root";
        mode = "0700";
      };

      services.borgbackup.jobs.full = common // {
        startAt = "weekly";
        paths = [
          home
          # Can't be recreated: secrets decryption key, Secure Boot keys, host identity
          "/var/lib/sops-nix"
          "/var/lib/sbctl"
          "/etc/ssh"
          "/etc/machine-id"
          # Stable uid/gid allocations, so restored files keep the right owners
          "/var/lib/nixos"
          # Service state
          "/var/lib/jellyfin"
          "/var/lib/jackett"
          "/var/lib/samba"
          "/var/lib/bluetooth"
          "/var/lib/cups"
          "/var/lib/libvirt"
          "/var/lib/radicle"
          # Old databases; MySQL isn't enabled anymore, so the files are static and safe to copy raw
          "/var/lib/mysql"
          "/root"
        ];

        # First match wins. `+` include, `-` exclude but still descend, `!` exclude and don't descend.
        patterns = codePatterns ++ [
          # Jellyfin: keep users/watch history/config, metadata and images are re-fetched
          "! sh:var/lib/jellyfin/metadata"
          "! sh:var/lib/jellyfin/log"
          "! sh:var/lib/jellyfin/data/transcodes"
          "! sh:var/lib/jellyfin/data/metadata"
          "! sh:root/.cache"

          # Re-downloadable / already on YouTube
          "+ pp:${h}/Videos/Insta360"
          "! sh:${h}/Videos/*"
          "! sh:${h}/YouTube"
          "! sh:${h}/Downloads"
          "! sh:${h}/Pictures/MariborMapping"
          "! sh:${h}/Pictures/.dtrash"
          "! sh:${h}/VirtualMachines/ISOs"

          # Steam: keep saves and config, skip games and recordings
          "! sh:${h}/.local/share/Steam/userdata/*/gamerecordings"
          "! sh:${h}/.local/share/Steam/steamapps/common"
          "! sh:${h}/.local/share/Steam/steamapps/shadercache"
          "! sh:${h}/.local/share/Steam/steamapps/workshop"
          "! sh:${h}/.local/share/Steam/steamapps/downloading"
          "! sh:${h}/.local/share/Steam/steamapps/compatdata/*/pfx/drive_c/windows"
          "! sh:${h}/.local/share/Steam/steamapps/compatdata/*/pfx/drive_c/Program Files*"
          "! sh:${h}/.local/share/Steam/steamapps/compatdata/*/pfx/drive_c/users/*/AppData/Local/Temp"
          "+ pp:${h}/.local/share/Steam/userdata"
          "+ pp:${h}/.local/share/Steam/config"
          "+ sh:${h}/.local/share/Steam/steamapps/compatdata/*/pfx/drive_c/users"
          "- sh:${h}/.local/share/Steam"

          # Heroic/other launchers: keep only Wine prefix user dirs (saves)
          "! sh:${h}/Games/**/drive_c/windows"
          "! sh:${h}/Games/**/drive_c/Program Files*"
          "+ sh:${h}/Games/Heroic/Prefixes/**/drive_c/users"
          "- sh:${h}/Games"

          # Caches, toolchains, models
          "! sh:${h}/.cache"
          "! sh:${h}/.ollama"
          "! sh:${h}/.rustup"
          "! sh:${h}/.cargo"
          "! sh:${h}/.npm"
          "! sh:${h}/.gradle"
          "! sh:${h}/.nuget"
          "! sh:${h}/.pub-cache"
          "! sh:${h}/.dartServer"
          "! sh:${h}/go"
          "! sh:${h}/Android"
          "! sh:${h}/.wine"
          "! sh:${h}/.t3"
          "! sh:${h}/*.duperemove*"
          "! sh:${h}/duperemove.hash"
          "! sh:${h}/*.log"
          "! sh:${h}/.local/share/Trash"
          "! sh:${h}/.local/share/containers"
          "! sh:${h}/.local/share/pnpm"
          "! sh:${h}/.local/share/umu"
          "! sh:${h}/.local/share/lutris"
          "! sh:${h}/.local/share/rembg"
          "! sh:${h}/.local/share/baloo"
          "! sh:${h}/.local/share/NuGet"

          # Electron/Chromium caches inside .config
          "! sh:${h}/.config/**/Cache"
          "! sh:${h}/.config/**/Code Cache"
          "! sh:${h}/.config/**/GPUCache"
          "! sh:${h}/.config/**/DawnCache"
          "! sh:${h}/.config/**/DawnGraphiteCache"
          "! sh:${h}/.config/**/Service Worker/CacheStorage"
          "! sh:${h}/.config/**/component_crx_cache"
          "! sh:${h}/.config/**/Crash Reports"
          "! sh:${h}/.config/heroic/tools"
        ];

        # borg has no 6-month bucket; two quarterlies cover the 6-12 month range
        prune.keep = {
          weekly = 4;
          monthly = 6;
          "3monthly" = 2;
          yearly = -1;
        };
      };
    };
}

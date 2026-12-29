{ den, ... }:
{
  den.hosts.x86_64-linux.workstation.users.vladexa = { };

  den.aspects.workstation.includes = with den.aspects; [
    base
    amd

    # bore
    # davinci
    backup
    dank-material-shell
    distrobox
    dolphin
    gaming
    hyprland
    images
    jackett
    jellyfin
    matrix-client
    rusticl
    twitch
  ];
}

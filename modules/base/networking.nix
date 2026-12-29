{
  den.aspects.base.nixos =
    {
      config,
      lib,
      options,
      ...
    }:
    {
      networking = {
        nftables.enable = lib.mkDefault true;
        networkmanager.enable = lib.mkDefault true; # Easiest to use and most distros use this by default.
        timeServers = options.networking.timeServers.default ++ [ "time.cloudflare.com" ];

        # DoH
        nameservers = [
          "127.0.0.1"
          "::1"
        ];
        networkmanager.dns = "none";
      };
      systemd.network.networks."99-ethernet-default-dhcp" = {
        dhcpV4Config.UseDNS = false;
        dhcpV6Config.UseDNS = false;
        ipv6AcceptRAConfig.UseDNS = false;
        networkConfig.DNS = config.networking.nameservers;
      };

      services = {
        dnscrypt-proxy = {
          enable = true;
          # Settings reference:
          # https://github.com/DNSCrypt/dnscrypt-proxy/blob/master/dnscrypt-proxy/example-dnscrypt-proxy.toml
          settings = {
            ipv6_servers = true;
            require_dnssec = true;
            http3 = true;
            listen_addresses = [ "[::1]:53" ];
            # Add this to test if dnscrypt-proxy is actually used to resolve DNS requests
            # query_log.file = "/var/log/dnscrypt-proxy/query.log";
            sources.public-resolvers = {
              urls = [
                "https://raw.githubusercontent.com/DNSCrypt/dnscrypt-resolvers/master/v3/public-resolvers.md"
                "https://download.dnscrypt.info/resolvers-list/v3/public-resolvers.md"
              ];
              cache_file = "/var/cache/dnscrypt-proxy/public-resolvers.md";
              minisign_key = "RWQf6LRCGA9i53mlYecO4IzT51TGPpvWucNSCh1CBM0QTaLn73Y7GFO3";
            };

            # You can choose a specific set of servers from https://github.com/DNSCrypt/dnscrypt-resolvers/blob/master/v3/public-resolvers.md
            server_names = [
              "quad9-doh-ip4-port443-filter-ecs-pri"
              "quad9-doh-ip6-port443-filter-ecs-pri"
              "cloudflare"
              "cloudflare-ipv6"
              "google"
              "google-ipv6"
            ];
          };
        };
      };
    };
}

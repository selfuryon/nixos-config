{
  flake.modules.nixos.base = {
    # DNS: apps → unbound (127.0.0.1:53) → dnscrypt-proxy (127.0.0.1:5353) → encrypted upstreams.
    # unbound sits in front because it chases CNAME chains itself: a public name that is a CNAME
    # to a private zone (e.g. *.ts.net) gets resolved through that zone's forward-zone, which a
    # plain forwarder like dnscrypt-proxy (or glibc) never does. unbound's module also points
    # networking.nameservers at 127.0.0.1/::1.
    networking.dhcpcd.extraConfig = "nohook resolv.conf";

    services.unbound = {
      enable = true;
      settings = {
        server.do-not-query-localhost = false; # needed to forward to dnscrypt-proxy on localhost
        forward-zone = [
          {
            name = ".";
            forward-addr = [
              "127.0.0.1@5353"
              "::1@5353"
            ];
          }
        ];
      };
    };

    services.dnscrypt-proxy = {
      enable = true;
      settings = {
        listen_addresses = [
          "127.0.0.1:5353"
          "[::1]:5353"
        ];
        ipv6_servers = true;
        require_dnssec = true;

        sources.public-resolvers = {
          urls = [
            "https://raw.githubusercontent.com/DNSCrypt/dnscrypt-resolvers/master/v3/public-resolvers.md"
            "https://download.dnscrypt.info/resolvers-list/v3/public-resolvers.md"
          ];
          cache_file = "/var/lib/dnscrypt-proxy2/public-resolvers.md";
          minisign_key = "RWQf6LRCGA9i53mlYecO4IzT51TGPpvWucNSCh1CBM0QTaLn73Y7GFO3";
        };
      };
    };

    systemd.services.dnscrypt-proxy.serviceConfig = {
      StateDirectory = "dnscrypt-proxy";
    };
  };
}

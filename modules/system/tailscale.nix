let
  # MagicDNS zone of the tailnet (tailscale status --json | jq .MagicDNSSuffix).
  magicDnsZone = "tail74c96.ts.net.";
in
{
  flake.modules.nixos.tailscale = {
    services.tailscale = {
      enable = true;
      # Keep /etc/resolv.conf on the local unbound instead of 100.100.100.100: MagicDNS forwards
      # public names upstream and returns "CNAME → *.ts.net + NXDOMAIN" as is, and glibc does not
      # follow the CNAME. unbound does, and asks MagicDNS for the tailnet zone below.
      extraSetFlags = [ "--accept-dns=false" ];
    };

    services.unbound.settings = {
      server = {
        domain-insecure = [ magicDnsZone ]; # MagicDNS answers are unsigned
        # DNS rebinding guard: drop tailnet addresses from answers unless the record belongs to
        # the tailnet or the company zone, so a random public name cannot point at tailnet hosts.
        private-address = [
          "100.64.0.0/10"
          "fd7a:115c:a1e0::/48"
        ];
        private-domain = [
          magicDnsZone
          "p2p.org."
        ];
      };
      forward-zone = [
        {
          name = magicDnsZone;
          forward-addr = "100.100.100.100";
        }
      ];
    };

    networking.firewall = {
      checkReversePath = "loose";
      allowedUDPPorts = [ 41641 ]; # Facilitate firewall punching
    };
    boot.kernel.sysctl = {
      "net.ipv4.conf.tailscale0.rp_filter" = 2;
    };
  };
}

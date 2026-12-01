{
  # trippy (mtr-like traceroute TUI) needs raw sockets; the NixOS module installs
  # it with CAP_NET_RAW so it runs without root.
  flake.modules.nixos.base.programs.trippy.enable = true;
}

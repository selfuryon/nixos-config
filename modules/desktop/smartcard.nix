{
  # YubiKey as an OpenPGP smart card: pcscd lets ykman (and gpg) share the CCID interface.
  flake.modules.nixos.desktop = {
    services.pcscd.enable = true;
  };

  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.yubikey-manager ]; # ykman

      # scdaemon's built-in CCID driver grabs the key exclusively and locks ykman out;
      # go through pcscd instead.
      programs.gpg.scdaemonSettings.disable-ccid = true;
    };
}

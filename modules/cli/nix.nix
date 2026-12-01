{ inputs, ... }:
{
  # nh wraps nixos-rebuild: nom build tree, a package diff before switching, and
  # generation cleanup. It replaces nix.gc (see nix.nix), which only collects
  # unreferenced paths and never drops old generations.
  flake.modules.nixos.base = {
    programs.nh = {
      enable = true;
      flake = "/home/syakovlev/src/personal/nixos-config";
      clean = {
        enable = true;
        dates = "weekly";
        extraArgs = "--keep-since 14d --keep 10";
      };
    };
  };

  flake.modules.homeManager.cli =
    { pkgs, ... }:
    {
      # nix-index with a prebuilt database: `, <cmd>` runs a program that is not
      # installed, and an unknown command suggests the package that ships it.
      imports = [ inputs.nix-index-database.homeModules.nix-index ];
      programs.nix-index-database.comma.enable = true;

      home.packages = with pkgs; [
        nix-output-monitor
        nvd
      ];
    };
}

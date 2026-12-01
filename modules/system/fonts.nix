{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      # Select internationalisation properties.
      i18n.defaultLocale = "en_GB.UTF-8";
      # Use the stock all-locales package from cache.nixos.org instead of a custom
      # en_GB-only build, which Hydra never caches and which rebuilds glibc's tree locally.
      i18n.glibcLocales = pkgs.glibcLocales;
      # i18n.extraLocaleSettings = {
      #   LANGUAGE = "en_GB.UTF-8";
      #   LC_TIME = "en_GB.UTF-8";
      #   LC_ALL = "en_GB.UTF-8";
      # };
      fonts = {
        enableDefaultPackages = true;
        packages = with pkgs; [
          terminus_font
          monaspace
          inter
          input-fonts
          jetbrains-mono
          noto-fonts
          nerd-fonts.symbols-only
        ];

        fontconfig = {
          defaultFonts = {
            serif = [ "Noto Serif" ];
            sansSerif = [ "Noto Sans" ];
            monospace = [ "JetBrains Mono" ];
          };
        };
      };
      console = {
        font = "Lat2-Terminus16";
        keyMap = "us";
      };
    };
}

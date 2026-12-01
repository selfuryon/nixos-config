{
  flake.modules.homeManager.cli =
    {
      pkgs,
      config,
      ...
    }:
    {
      home.shellAliases = {
        # Git
        gc = "${pkgs.git}/bin/git commit";
        gd = "${pkgs.git}/bin/git diff";
        ga = "${pkgs.git}/bin/git add";
        gs = "${pkgs.git}/bin/git status";
        gph = "${pkgs.git}/bin/git push";
        gl = "${pkgs.git}/bin/git ll";
        gpl = "${pkgs.git}/bin/git pull";
        lg = "${pkgs.lazygit}/bin/lazygit";

        # Nix
        # nh reads the flake path from NH_FLAKE (cli/nix.nix)
        nrs = "nh os switch";
        nrb = "nh os build";
        # Fallback without nh; path: also picks up files not yet added to git
        nrs1 = "doas nixos-rebuild switch --flake path:${config.home.homeDirectory}/src/personal/nixos-config";
        nrb1 = "doas nixos-rebuild build --flake path:${config.home.homeDirectory}/src/personal/nixos-config";
        nfu = "nix flake update";

        # Kubernetes
        k = "kubectl";
        kx = "kubectx";
        kns = "kubens";
        tf = "terraform";
        tg = "terragrunt";

        # Other
        cat = "${pkgs.bat}/bin/bat --paging=never --style=plain";
        ip = "ip --color --brief";
        # less = "${pkgs.tailspin}/bin/tspin";
        more = "${pkgs.bat}/bin/bat --paging=always";
        # wget = "${pkgs.wget2}/bin/wget2";
      };

      home.sessionVariables = {
        # nushell envs: nixos/roles/user/terminal/cli/nushell.nix
        EDITOR = "hx";
        SSH_AUTH_SOCK = "$XDG_RUNTIME_DIR/ssh-agent";
        KUBECONFIG = "${config.xdg.configHome}/kubernetes";
        CLAUDE_CONFIG_DIR = "${config.xdg.configHome}/claude";
      };

      # television ships its channels ("cable") separately; `tv update-channels`
      # would download them into this read-only dir. Install the ones from the
      # packaged source instead. nu-history reads nushell's own history file,
      # which atuin leaves nearly empty, so point it at atuin.
      xdg.configFile."television/cable".source = pkgs.runCommand "television-cable" { } ''
        cp -r ${pkgs.television.src}/cable/unix "$out"
        chmod -R u+w "$out"
        cat > "$out/nu-history.toml" <<'TOML'
        [metadata]
        name = "nu-history"
        description = "Shell history from atuin"

        [source]
        command = "atuin history list --cmd-only --reverse=false | awk '!seen[$0]++'"
        no_sort = true
        frecency = false
        TOML
      '';

      my.persist.directories = [
        ".local/share/atuin"
        ".local/share/zoxide"
        ".cache/tealdeer"
      ];

      programs = {
        zoxide.enable = true;
        carapace = {
          enable = true;
          # Integration is wired up manually in nushell.nix: carapace's completer
          # declares the positional `spans` parameter, deprecated in nushell 0.116.
          enableNushellIntegration = false;
        };
        atuin = {
          enable = true;
          enableFishIntegration = true;
          # Integration is wired up manually below: atuin's own init script registers
          # both its Ctrl-R and Up keybindings under the name `atuin`, and nushell
          # >= 0.115 warns on every startup that multiple keybindings share a name.
          enableNushellIntegration = false;
          settings = {
            style = "compact";
            # "skim" was removed in atuin 18.x; "daemon-fuzzy" needs the atuin daemon
            search_mode = "fuzzy";
          };
        };
        yazi = {
          enable = true;
          enableFishIntegration = true;
          enableNushellIntegration = true;
        };
        bat = {
          enable = true;
          extraPackages = with pkgs.bat-extras; [
            batwatch
            prettybat
          ];
        };
        bottom.enable = true;
        # tldr pages client; a user timer refreshes the page cache.
        tealdeer = {
          enable = true;
          enableAutoUpdates = true;
        };
        television = {
          enable = true;
          # Shell integration is wired up manually in nushell.nix; fish keeps
          # fzf's widgets, since tv's would also take atuin's Ctrl-R.
          enableNushellIntegration = false;
          enableFishIntegration = false;
          enableBashIntegration = false;
          enableZshIntegration = false;
        };
        jq.enable = true;
      };
    };
}

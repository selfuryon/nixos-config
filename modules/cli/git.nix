{
  flake.modules.homeManager.cli =
    { pkgs, ... }:
    {
      # Git configuration
      xdg.configFile = {
        "git/personal.signers".text = ''
          selfuryon@pm.me sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAINYdsT4VN/wSd6sz97zfw//PFROUOEIB7iPBUOg+UVUPAAAACnNzaDpvcmFuZ2U= yubikey-orange-5c
          selfuryon@pm.me sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIFcKPbtGJYukDa2voe87fyGJZjjbtkS+18p/Fmbg1ao5AAAACHNzaDpncmF5 yubikey-gray-5c
          # Retired keys: still trusted for commits made before the switch to the 5C keys.
          selfuryon@pm.me valid-before="20261202" sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIOacgO1zUpZZQjFdgVjuJgZsTDATpAcgv1R2499P++FrAAAABHNzaDo= yubikey-blue [private]
          selfuryon@pm.me valid-before="20261202" sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIP4nC3WpNBQDVMqmu9OOjoipj2lFuGJqYxierC1xjec8AAAABHNzaDo= yubikey-grey [private]
        '';
      };
      programs = {
        git = {
          enable = true;
          settings = {
            user.name = "Sergey Yakovlev";
            user.email = "selfuryon@pm.me";
            init.defaultBranch = "main";
            pull.rebase = true;
            push.autoSetupRemote = true;
            gpg.format = "ssh";
            gpg.ssh.allowedSignersFile = "~/.config/git/personal.signers";
            url."git@github.com:p2p-org/".insteadOf = "https://github.com/p2p-org/";
            aliases = {
              co = "checkout";
              ci = "commit";
              st = "status";
              br = "branch";
              ll = "log --graph --abbrev-commit --decorate --format=format:'%C(bold blue)%h%C(reset) - %C(bold green)(%ar)%C(reset) %C(white)%s%C(reset) %C(dim white) <%an>%C(reset)%C(bold yellow)%d%C(reset)' --all";
            };
          };
          signing = {
            signByDefault = true;
            key = "~/.ssh/keys/personal/yubikey-orange-5c.pub";
          };
        };

        # Structural diffs: compares syntax trees instead of lines.
        difftastic = {
          enable = true;
          git.enable = true;
          jujutsu.enable = true;
          options.background = "light";
        };

        # Syntax-aware merge driver for git and jj conflicts.
        mergiraf = {
          enable = true;
          enableGitIntegration = true;
          enableJujutsuIntegration = true;
        };

        # jj on top of the same git repos; commits are signed like git's.
        jujutsu = {
          enable = true;
          settings = {
            user = {
              name = "Sergey Yakovlev";
              email = "selfuryon@pm.me";
            };
            signing = {
              behavior = "own";
              backend = "ssh";
              key = "~/.ssh/keys/personal/yubikey-orange-5c.pub";
              backends.ssh.allowed-signers = "~/.config/git/personal.signers";
            };
          };
        };
        jjui.enable = true;
      };

      home.packages = [ pkgs.git-absorb ];
    };
}

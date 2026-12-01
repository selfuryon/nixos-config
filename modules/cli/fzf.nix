{
  flake.modules.homeManager.cli = {
    programs.fzf = {
      enable = true;
      enableNushellIntegration = false;
      # Atuin owns Ctrl-R for history search
      historyWidget.command = "";
      # fd honours .gitignore and is much faster than the default find.
      defaultCommand = "fd --type f --hidden --exclude .git";
      fileWidget = {
        command = "fd --type f --hidden --exclude .git";
        options = [ "--preview 'bat --color=always --style=numbers --line-range=:300 {}'" ];
      };
      changeDirWidget = {
        command = "fd --type d --hidden --exclude .git";
        options = [ "--preview 'tree -C {} | head -200'" ];
      };
    };
  };
}

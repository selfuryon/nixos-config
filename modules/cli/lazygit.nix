{
  flake.modules.homeManager.cli = {
    programs.lazygit = {
      enable = true;
      settings = {
        gui.theme = {
          lightTheme = true;
        };
        # Show diffs through difftastic (cli/git.nix).
        git.diffRenderers = [
          {
            type = "extDiff";
            command = "difft --color=always --background=light";
          }
        ];
      };
    };
  };
}

{
  flake.modules.homeManager.delta = {
    programs.delta = {
      enable = true;
      enableGitIntegration = true;
      options = {
        line-numbers = true;
        navigate = true;
        dark = true;

        syntax-theme = "gruvbox-dark";

        minus-style = "syntax #3a1614";
        plus-style = "syntax #1f2a14";

        # Use a fixed foreground because gray comments are unreadable on the brighter backgrounds.
        minus-emph-style = "#fbf1c7 #7c2a22";
        plus-emph-style = "#fbf1c7 #4b5a1c";

        line-numbers-minus-style = "#fb4934";
        line-numbers-plus-style = "#b8bb26";
        line-numbers-zero-style = "#928374";
      };
    };
  };
}

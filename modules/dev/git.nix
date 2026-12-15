{
  flake.modules.homeManager.git = {
    programs.git = {
      enable = true;

      settings = {
        merge = {
          conflictStyle = "zdiff3";
        };

        push = {
          autoSetupRemote = true;
        };

        init = {
          defaultBranch = "main";
        };

        fetch = {
          prune = true;
        };

        alias = {
          gone = ''!git fetch --prune && git for-each-ref --format '%(refname:short) %(upstream:track)' refs/heads | awk '$2 == "[gone]" {print $1}' | xargs -r git branch -D'';
          gone-dry = ''!git fetch --prune && git for-each-ref --format '%(refname:short) %(upstream:track)' refs/heads | awk '$2 == "[gone]" {print $1}' '';
        };
      };
    };
  };
}

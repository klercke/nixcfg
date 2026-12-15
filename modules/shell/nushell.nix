{
  flake.modules.homeManager.nushell = {
    programs.nushell = {
      enable = true;

      # stateVersion 25.11 defaults this to false.
      # Without it, nu started outside zsh misses home.sessionVariables.
      loadSessionVariables = true;

      settings = {
        show_banner = false;
        edit_mode = "emacs";
        footer_mode = "auto";

        history = {
          file_format = "sqlite";
          max_size = 100000;
          sync_on_enter = true;
          isolation = false;
        };

        completions = {
          algorithm = "fuzzy";
          case_sensitive = false;
          quick = true;
          partial = true;
        };

        table = {
          mode = "rounded";
          index_mode = "auto";
        };

      };

      extraConfig = ''
        $env.config.hooks.display_output = {||
          if (term size).columns >= 100 { table -e --icons } else { table --icons }
        }
      '';

      # eza's nushell integration is off so the builtin ls stays structured.
      # The plain `eza` alias (with extraOptions from eza.nix) is still defined by Home Manager.
      shellAliases = {
        la = "eza -a";
        lt = "eza --tree";
      };
    };

    # External command completions (git, nix, podman, tofu, ...).
    programs.carapace.enable = true;
  };
}

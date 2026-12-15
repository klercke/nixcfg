# `devshell <lang>` points direnv at one of nixcfg's portable shells for the
# current repo without leaving anything in that repo's tracked files.
{
  flake.modules.homeManager.devshell = {
    programs.zsh.initContent = ''
      devshell() {
        if [[ -z $1 ]]; then
          print -u2 "usage: devshell <go|iac|python|rust|web>"
          return 1
        fi
        local root exclude
        root=$(git rev-parse --show-toplevel 2>/dev/null) || {
          print -u2 "devshell: not inside a git repository"
          return 1
        }
        if [[ -e $root/.envrc ]]; then
          print -u2 "devshell: $root/.envrc already exists"
          return 1
        fi
        exclude=$(git -C "$root" rev-parse --path-format=absolute --git-path info/exclude)
        mkdir -p "''${exclude:h}"
        local entry
        for entry in .envrc .direnv; do
          grep -qxF "$entry" "$exclude" 2>/dev/null || print -r -- "$entry" >> "$exclude"
        done
        print -r -- "use flake $HOME/nixcfg#$1" > "$root/.envrc"
        direnv allow "$root"
      }
    '';

    programs.nushell.extraConfig = ''
      def "nu-complete devshell" [] { [go iac python rust web] }

      # Point direnv at one of nixcfg's portable shells for the current repo.
      def devshell [lang: string@"nu-complete devshell"] {
        let toplevel = ^git rev-parse --show-toplevel | complete
        if $toplevel.exit_code != 0 {
          error make --unspanned { msg: "devshell: not inside a git repository" }
        }
        let root = $toplevel.stdout | str trim

        let envrc = $root | path join .envrc
        if ($envrc | path exists) {
          error make --unspanned { msg: $"devshell: ($envrc) already exists" }
        }

        let exclude = ^git -C $root rev-parse --path-format=absolute --git-path info/exclude | str trim
        mkdir ($exclude | path dirname)
        let existing = if ($exclude | path exists) { open --raw $exclude | lines } else { [] }
        for entry in [.envrc .direnv] {
          if $entry not-in $existing {
            $"($entry)\n" | save --append $exclude
          }
        }

        $"use flake ($env.HOME)/nixcfg#($lang)\n" | save $envrc
        ^direnv allow $root
      }
    '';
  };
}

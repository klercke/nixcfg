# `gib <issue>` creates a branch linked to a GitHub issue and checks it out.
# The suggested name is <prefix>/<slugified issue title>.
# Press Enter to accept or type a replacement.
{
  flake.modules.homeManager.gh-issue-branch = {
    programs.zsh.initContent = ''
      gib() {
        if [[ -z $1 ]]; then
          print -u2 "usage: gib <issue> [prefix]"
          return 1
        fi
        local num=$1 prefix=''${2:-feat}
        local title slug branch
        title=$(gh issue view "$num" --json title -q .title) || return
        slug=$(print -r -- "''${(L)title}" | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//' | cut -c1-50 | sed -E 's/-+$//')
        branch="$prefix/$slug"
        vared -p "Branch: " branch
        [[ -n $branch ]] || return 1
        gh issue develop "$num" --name "$branch" --checkout
      }
    '';

    programs.nushell.extraConfig = ''
      def "nu-complete gib prefix" [] { [feat fix chore docs refactor test] }

      # Create a branch linked to a GitHub issue and check it out.
      def gib [
        issue: int
        --prefix (-p): string@"nu-complete gib prefix" = "feat"
      ] {
        let view = ^gh issue view $issue --json title | complete
        if $view.exit_code != 0 {
          error make --unspanned { msg: $"gib: ($view.stderr | str trim)" }
        }

        let slug = $view.stdout
          | from json
          | get title
          | str lowercase
          | str replace --all --regex '[^a-z0-9]+' '-'
          | str trim --char '-'
          | str substring 0..49
          | str trim --right --char '-'
        let suggested = $"($prefix)/($slug)"

        let answer = input $"Branch [($suggested)]: " | str trim
        let branch = if ($answer | is-empty) { $suggested } else { $answer }

        ^gh issue develop $issue --name $branch --checkout
      }
    '';
  };
}

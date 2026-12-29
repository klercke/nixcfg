# `gip <issue>` pushes the current branch and opens a PR that closes a GitHub issue.
# Labels and milestone are copied from the issue, and the PR is assigned to me.
# The title defaults to the first commit message.
{
  flake.modules.homeManager.gh-issue-pr = {
    programs.zsh.initContent = ''
      gip() {
        if [[ -z $1 ]]; then
          print -u2 "usage: gip <issue> [gh pr create flags]"
          return 1
        fi
        local num=$1 base title labels milestone
        shift
        labels=$(gh issue view "$num" --json labels -q '[.labels[].name] | join(",")') || return
        milestone=$(gh issue view "$num" --json milestone -q '.milestone.title // ""') || return
        base=$(gh repo view --json defaultBranchRef -q .defaultBranchRef.name) || return
        title=$(git log --reverse --format=%s "origin/$base..HEAD" | head -n 1)
        vared -p "Title: " title
        [[ -n $title ]] || return 1
        git push -u origin HEAD || return
        gh pr create --title "$title" --body "Closes #$num" --assignee @me \
          ''${labels:+--label=$labels} ''${milestone:+--milestone=$milestone} "$@"
      }
    '';

    programs.nushell.extraConfig = ''
      # Open a PR that closes a GitHub issue and copies its labels and milestone.
      def gip [
        issue: int
        --draft (-d)
      ] {
        let view = ^gh issue view $issue --json labels,milestone | complete
        if $view.exit_code != 0 {
          error make --unspanned { msg: $"gip: ($view.stderr | str trim)" }
        }

        let info = $view.stdout | from json
        let base = ^gh repo view --json defaultBranchRef -q .defaultBranchRef.name | str trim
        let suggested = ^git log --reverse --format=%s $"origin/($base)..HEAD" | lines | get 0? | default ""
        let answer = input $"Title [($suggested)]: " | str trim
        let title = if ($answer | is-empty) { $suggested } else { $answer }

        let labels = $info.labels | each {|l| ["--label" $l.name] } | flatten
        let milestone = if $info.milestone == null { [] } else { ["--milestone" $info.milestone.title] }
        let draft = if $draft { ["--draft"] } else { [] }

        ^git push -u origin HEAD
        ^gh pr create --title $title --body $"Closes #($issue)" --assignee @me ...$labels ...$milestone ...$draft
      }
    '';
  };
}

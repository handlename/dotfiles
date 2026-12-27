set -l dir (git worktree list --porcelain \
| string replace -rf '^worktree ' '' \
| fzf --no-multi --preview="git -C {} log --oneline -n 20")

if test -n "$dir"
    cd "$dir"
end

commandline --function repaint

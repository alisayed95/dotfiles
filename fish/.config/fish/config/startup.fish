# Runs when a new terminal opens, but not inside tmux or nvim
if not set -q TMUX; and not set -q NVIM; and type -q fastfetch
    fastfetch
end

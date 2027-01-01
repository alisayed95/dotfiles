function clear --description 'Clear the screen, and the scrollback in tmux'
    command clear
    if set -q TMUX
        tmux clear-history
    end
end

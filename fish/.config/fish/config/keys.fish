# Emacs keys (omarchy-fish defaults to vi mode)
fish_default_key_bindings

# fzf: Ctrl-R searches history, Ctrl-T picks files, Alt-C picks a folder
type -q fzf; and fzf --fish | source

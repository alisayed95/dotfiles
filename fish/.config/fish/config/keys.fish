# Emacs keys (omarchy-fish defaults to vi mode)
fish_default_key_bindings

# fzf: Ctrl-R searches history, Ctrl-T picks files, Alt-C picks a folder
type -q fzf; and fzf --fish | source

# Tab opens completions in fzf with a preview; Shift-Tab keeps fish's own menu
if functions -q fzf_complete
    set -gx FZF_COMPLETION_OPTS "--select-1 --exit-0 --height=60% --border=rounded --bind=tab:down,shift-tab:up --preview='_tab_preview {1}' --preview-window=right,50%,border-left"
    bind tab fzf_complete
    bind shift-tab complete-and-search
end

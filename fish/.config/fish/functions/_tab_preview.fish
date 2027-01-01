function _tab_preview --description 'Preview for Tab completion: folder tree or file contents'
    set -l path (string unescape -- $argv[1] | string replace -r '^~' $HOME)
    if test -d "$path"
        eza --tree --level=2 --icons --color=always -- $path
    else if test -f "$path"
        bat --style=numbers --color=always --line-range=:200 -- $path
    end
end

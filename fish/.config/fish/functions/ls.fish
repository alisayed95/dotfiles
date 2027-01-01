function ls --wraps=lsr --description 'List files with lsr'
    if type -q lsr
        lsr $argv
    else
        command ls $argv
    end
end

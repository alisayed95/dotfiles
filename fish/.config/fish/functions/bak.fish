function bak --description 'Back up files'
    if test (count $argv) -eq 0
        echo "Usage: bak <file>..."
        return 1
    end

    for file in $argv
        cp -i -- $file $file.bak
    end
end

# omarchy-fish's version uses --allow-dangerously-skip-permissions
function cx --description 'Claude Code in auto mode'
    printf "\033[2J\033[3J\033[H"
    claude --permission-mode auto $argv
end

# Mac only. Does the job that the omarchy-fish package does on Linux.
# On the Mac, link it to ~/.config/fish/conf.d/mac.fish
# Fish runs conf.d files before config.fish, so config.fish has the last word.

# Homebrew's programs: Apple Silicon, then Intel. Missing folders are skipped.
fish_add_path --global /opt/homebrew/bin /usr/local/bin

# Programs installed globally with pnpm
set -gx PNPM_HOME ~/Library/pnpm
fish_add_path --global $PNPM_HOME

# mise (Java, Node... versions) needs nothing here: Homebrew's mise
# turns itself on in every fish, scripts included.

# Only for shells you type in, not for scripts
if status is-interactive
    # Hide the welcome message
    set -g fish_greeting

    # Each tool prints fish code, and "source" runs it.
    # "type -q" checks that the tool is installed first.

    # Prompt
    type -q starship; and starship init fish | source

    # Smart cd: "cd dotf" jumps to ~/dotfiles once you've been there
    type -q zoxide; and zoxide init fish --cmd cd | source
end

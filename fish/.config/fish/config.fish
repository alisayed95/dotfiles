# Fish loads functions/ by itself. Everything else is imported here, in order.
# This runs after omarchy-fish (or mac.fish on the Mac), so these settings win.

set -l dir $__fish_config_dir/config

# Every shell, including scripts
source $dir/paths.fish
source $dir/env.fish

# Only shells you type in
if status is-interactive
    source $dir/keys.fish
    source $dir/colors.fish
    source $dir/abbr.fish
    source $dir/startup.fish
end

# This machine only: work settings, secrets. Not in the repo.
set -l local_config $__fish_config_dir/local.fish
test -f $local_config; and source $local_config

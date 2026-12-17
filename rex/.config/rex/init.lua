-- Rex config, migrated from tmux, Herdr, Ghostty and kitty.

-- tmux (prefix ctrl+s)
rex.bind("ctrl+s>ctrl+s", "pane.send_key", { key = "ctrl+s" })
rex.bind("ctrl+s>r", "client.config.reload")
rex.bind("ctrl+s>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+s>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+s>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+s>l", "pane.focus", { direction = "right" })
require("choose_tree")
rex.bind("ctrl+s>s", "choose_tree")                     -- s  choose-tree, in the palette (choose_tree.lua)

-- tmux defaults (not in tmux.conf), on the ctrl+s prefix
rex.bind("ctrl+s>c", "client.tab.new")
rex.bind("ctrl+s>z", "pane.zoom")
rex.bind("ctrl+s>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+s>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+s>n", "client.tab.next")
rex.bind("ctrl+s>p", "client.tab.previous")

-- More tmux defaults (prefix ctrl+s)
rex.bind("ctrl+s>shift+1", "pane.move_to_new_tab")          -- !  break-pane
rex.bind("ctrl+s>shift+4", "session.rename")                -- $  rename-session
rex.bind("ctrl+s>shift+7", "client.tab.close")              -- &  kill-window
rex.bind("ctrl+s>shift+9", "session.previous")              -- (  switch-client -p
rex.bind("ctrl+s>shift+0", "session.next")                  -- )  switch-client -n
rex.bind("ctrl+s>,", "client.tab.rename")                   -- ,  rename-window
rex.bind("ctrl+s>shift+;", "client.palette.toggle")         -- :  command-prompt
rex.bind("ctrl+s>shift+e", "pane.balance")                  -- E  select-layout -E
rex.bind("ctrl+s>[", "pane.copy_mode.enter")                -- [  copy-mode
rex.bind("ctrl+s>]", "pane.paste")                          -- ]  paste-buffer
rex.bind("ctrl+s>o", "pane.focus_next")                     -- o  select-pane -t :.+
rex.bind("ctrl+s>x", "pane.close")                          -- x  kill-pane

-- 0-9 select-window (tmux counts windows from 0, Rex tabs from 1)
for d = 0, 9 do
  rex.bind("ctrl+s>" .. d, "client.tab.goto", { index = d + 1 })
end

rex.bind("ctrl+s>f", "pane.new_floating")                   -- new floating pane

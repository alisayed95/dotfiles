-- tmux-style choose-tree for Rex, in the command palette: pick a session, then
-- one of its windows in a second popover; Esc there goes back. "New session…"
-- at the bottom starts one in a folder.
--
-- It runs as an action from your key press, so the switch is queued on the app
-- directly and works with Remote Control turned off.

local M = {}

local HOME = os.getenv("HOME") or ""
local TERMINAL = "com.superlogical.terminal"

---------------------------------------------------------------------------
-- Helpers

local function short_path(path)
  if path == nil then return nil end
  if HOME ~= "" and path:sub(1, #HOME) == HOME then
    return "~" .. path:sub(#HOME + 1)
  end
  return path
end

local function plural(n, word)
  return n .. " " .. word .. (n == 1 and "" or "s")
end

local function basename(path)
  return (path:gsub("/+$", ""):match("([^/]+)$")) or path
end

local function default_label(label)
  return label == nil or label == "" or label:match("^Window %x+$") ~= nil
end

---------------------------------------------------------------------------
-- Switching

local function switch(session_id, window_id)
  rex.client.queue("session.select", { session_id = session_id, window_id = window_id })
end

---------------------------------------------------------------------------
-- Reading sessions

-- Collect the block IDs in a layout tree.
local function collect_blocks(node, out)
  if node == nil then return out end
  if node.block_id then
    table.insert(out, node.block_id)
  elseif node.split then
    collect_blocks(node.split.before, out)
    collect_blocks(node.split.after, out)
  end
  return out
end

local function call_block(session_id, block_id, method)
  return rex.call("block.method", {
    session_id = session_id, block_id = block_id, method = method,
  })
end

-- What a terminal runs, where, and the status its program reported, if that
-- report came from the program still in the foreground.
local function inspect_block(session_id, block_id)
  local info = {}
  local p = call_block(session_id, block_id, "process")
  local fg = p and p.foreground
  if fg then info.command, info.cwd, info.pid = fg.name, fg.cwd, fg.pid end

  local st = call_block(session_id, block_id, "program_status")
  for _, r in ipairs((st and st.records) or {}) do
    if r.id == nil and r.owner and r.owner.pid == info.pid then
      info.state = r.state
    end
  end
  return info
end

-- Worst first: what most needs you.
local RANK = { blocked = 4, error = 3, working = 2, done = 1 }
local SHOWN = { blocked = "needs you", error = "error", working = "working", done = "done" }

local function worse(a, b)
  if (RANK[b] or 0) > (RANK[a] or 0) then return b end
  return a
end

local function read_window(session_id, w, index, active_window_id)
  local tiled = {}
  for _, layer in ipairs(w.layers or {}) do
    if layer.kind == "tiled" then collect_blocks(layer.layout, tiled) end
  end

  local focused, state = nil, nil
  for _, id in ipairs(tiled) do
    local info = inspect_block(session_id, id)
    state = worse(state, info.state)
    if focused == nil or id == w.focused_block_id then focused = info end
  end
  focused = focused or {}

  return {
    window_id = w.window_id,
    index = index,
    name = (not default_label(w.label)) and w.label or focused.command or "?",
    cwd = focused.cwd,
    panes = #tiled,
    state = RANK[state] and state or nil,
    active = w.window_id == active_window_id,
  }
end

-- Every session and its windows, in Rex's order.
function M.sessions(current_session_id)
  local list, err = rex.call("session.list")
  if list == nil then error(err, 0) end

  local sessions = {}
  for _, s in ipairs(list.sessions or {}) do
    -- Other sessions can only be viewed once this connection attaches.
    if s.session_id ~= current_session_id then
      rex.call("session.attach", { session_id = s.session_id })
    end
    local view = rex.call("session.view", { session_id = s.session_id })
    if view ~= nil then
      local windows, state = {}, nil
      for i, w in ipairs(view.windows or {}) do
        local win = read_window(s.session_id, w, i, view.active_window_id)
        state = worse(state, win.state)
        table.insert(windows, win)
      end
      table.insert(sessions, {
        session_id = s.session_id,
        label = s.label,
        current = s.session_id == current_session_id,
        windows = windows,
        state = state,
      })
    end
  end
  return sessions
end

---------------------------------------------------------------------------
-- Popovers

local NEW = "+new"

local function pick_session(sessions)
  local items = {}
  for _, s in ipairs(sessions) do
    local names = {}
    for _, w in ipairs(s.windows) do table.insert(names, w.name) end
    local detail = s.current and "attached" or nil
    if s.state then
      detail = SHOWN[s.state] .. (detail and (" · " .. detail) or "")
    end
    table.insert(items, {
      id = s.session_id,
      title = s.label,
      subtitle = #names > 0 and table.concat(names, " · ") or "no windows",
      icon = "server",
      detail = detail,
    })
  end
  table.insert(items, { id = NEW, title = "New session…", icon = "plus" })
  return rex.ui.pick{
    title = "Choose session",
    placeholder = "Filter sessions",
    items = items,
  }
end

-- One session's windows. Returns a window ID, or "*" for the whole session
-- (its active window). Esc returns nil, which goes back.
local function pick_window(s)
  local items = {
    { id = "*", title = "Open " .. s.label, subtitle = "Where you left it",
      icon = "server" },
  }
  for _, w in ipairs(s.windows) do
    local details = {}
    if w.state then table.insert(details, SHOWN[w.state]) end
    if w.active then table.insert(details, "active") end
    if w.panes > 1 then table.insert(details, plural(w.panes, "pane")) end
    table.insert(items, {
      id = w.window_id,
      title = w.index .. ": " .. w.name,
      subtitle = short_path(w.cwd),
      icon = "terminal",
      detail = #details > 0 and table.concat(details, " · ") or nil,
    })
  end
  return rex.ui.pick{
    title = s.label,
    placeholder = "Filter windows · Esc to go back",
    items = items,
  }
end

local function zoxide_dirs()
  for _, bin in ipairs({ "zoxide", "/opt/homebrew/bin/zoxide", "/usr/local/bin/zoxide" }) do
    local r = rex.exec({ bin, "query", "--list" }, { timeout = 5 })
    if r and r.ok then
      local dirs = {}
      for line in r.stdout:gmatch("[^\n]+") do
        table.insert(dirs, line)
        if #dirs >= 500 then break end
      end
      return dirs
    end
  end
  return {}
end

-- Ask for a folder and a name, create the session, and return its ID.
-- Returns nil when you cancel.
local function new_session()
  local items = {}
  for _, dir in ipairs(zoxide_dirs()) do
    table.insert(items, { id = dir, title = basename(dir), subtitle = short_path(dir), icon = "folder" })
  end
  if #items == 0 then
    table.insert(items, { id = HOME, title = "~", subtitle = HOME, icon = "folder" })
  end

  local dir = rex.ui.pick{
    title = "New session in…",
    placeholder = "Filter folders, or type a path",
    allow_other = true,
    items = items,
  }
  if dir == nil then return nil end
  if type(dir) == "table" then
    dir = dir.text:gsub("^~", HOME)
  end

  local name = rex.ui.input{
    title = "Session name",
    value = basename(dir),
    confirm = "Create session",
  }
  if name == nil then return nil end

  local created, err = rex.call("session.create", {
    label = name ~= "" and name or nil,
    initial_windows = {
      { layout = rex.layout.block{ flavor = TERMINAL .. ".shell", options = { cwd = dir } } },
    },
  })
  if created == nil then error("choose_tree: " .. tostring(err), 0) end
  return created.session_id
end

---------------------------------------------------------------------------
-- Actions

rex.action{
  name = "choose_tree",
  title = "Choose Tree…",
  description = "Pick a session, then one of its windows (tmux choose-tree).",
  category = "Sessions",
  keywords = "tmux tree sessions windows switch",
  run = function(ctx)
    local sessions = M.sessions(ctx.session_id)
    local by_id = {}
    for _, s in ipairs(sessions) do by_id[s.session_id] = s end

    while true do
      local session_id, why = pick_session(sessions)
      if session_id == nil then
        if why ~= "cancelled" then error("choose_tree: " .. why, 0) end
        return
      end

      if session_id == NEW then
        local id = new_session()
        if id then return switch(id) end
      else
        local s = by_id[session_id]
        local window_id = "*"
        if #s.windows > 1 then
          window_id, why = pick_window(s)
          if window_id == nil and why ~= "cancelled" then
            error("choose_tree: " .. why, 0)
          end
        end
        -- nil means Esc: back to the sessions, like tmux collapsing a session.
        if window_id ~= nil then
          return switch(session_id, window_id ~= "*" and window_id or nil)
        end
      end
    end
  end,
}

return M

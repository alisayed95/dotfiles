-- Colorscheme that follows the system theme.
--
-- On Omarchy, the current theme ships a lazy.nvim spec at
-- ~/.local/state/omarchy/current/theme/neovim.lua (written for LazyVim: a
-- plugin spec, plus a LazyVim entry naming the colorscheme). It is read at
-- startup, and watched while Neovim runs so a theme switch applies live.
--
-- Anywhere else (macOS), the file doesn't exist and Catppuccin Mocha is used.

local M = {}

local fallback = {
  plugins = { { "catppuccin/nvim", name = "catppuccin", priority = 1000 } },
  colorscheme = "catppuccin-mocha",
}

local omarchy_dir = vim.fn.expand("~/.local/state/omarchy/current")
local omarchy_file = omarchy_dir .. "/theme/neovim.lua"

local function plugin_name(spec)
  return spec.name or spec[1]:match("[^/]+$")
end

-- Splits an Omarchy neovim.lua into its plugin specs and colorscheme name
local function parse(file)
  local ok, specs = pcall(dofile, file)
  if not ok or type(specs) ~= "table" then
    return {}, nil
  end
  local plugins, colorscheme = {}, nil
  for _, spec in ipairs(specs) do
    if spec[1] == "LazyVim/LazyVim" then
      colorscheme = spec.opts and spec.opts.colorscheme
    elseif type(spec[1]) == "string" then
      table.insert(plugins, spec)
    end
  end
  return plugins, colorscheme
end

-- Returns { plugins = { lazy specs }, colorscheme = "name" }
function M.read()
  if vim.fn.filereadable(omarchy_file) == 1 then
    local plugins, colorscheme = parse(omarchy_file)
    if colorscheme then
      for _, spec in ipairs(plugins) do
        spec.lazy = false
      end
      return { plugins = plugins, colorscheme = colorscheme }
    end
  end
  return vim.deepcopy(fallback)
end

-- The current theme's plugins, plus every other Omarchy theme's colorscheme
-- plugin installed but not loaded, so switching to any theme works live.
-- Without Omarchy this is just the fallback.
function M.specs()
  local theme = M.read()
  local specs, seen = theme.plugins, {}
  for _, spec in ipairs(specs) do
    seen[plugin_name(spec)] = true
  end

  local files = vim.list_extend(
    vim.fn.glob("/usr/share/omarchy/themes/*/neovim.lua", false, true),
    vim.fn.glob("~/.config/omarchy/themes/*/neovim.lua", false, true)
  )
  -- Themes without their own neovim.lua are generated from this template
  table.insert(files, "/usr/share/omarchy/default/themed/neovim.lua.tpl")

  for _, file in ipairs(files) do
    if vim.fn.filereadable(file) == 1 then
      for _, spec in ipairs((parse(file))) do
        local name = plugin_name(spec)
        if not seen[name] then
          seen[name] = true
          table.insert(specs, { spec[1], name = spec.name, branch = spec.branch, lazy = true })
        end
      end
    end
  end
  return specs
end

local function set_colorscheme(name)
  vim.cmd("highlight clear")
  vim.o.background = "dark" -- light themes switch it back themselves
  if not pcall(vim.cmd.colorscheme, name) then
    vim.notify("theme: colorscheme '" .. name .. "' not found", vim.log.levels.WARN)
  end
end

-- Re-read the theme and apply it to the running Neovim
local function reload()
  local theme = M.read()
  local config = require("lazy.core.config")
  local loader = require("lazy.core.loader")

  for _, spec in ipairs(theme.plugins) do
    local plugin = config.plugins[plugin_name(spec)]
    if not plugin then
      vim.notify("theme: restart Neovim to install " .. spec[1], vim.log.levels.WARN)
      return
    end
    loader.load(plugin, { cmd = "theme" })
    -- Run setup() again with the new theme's options (e.g. a new palette)
    if spec.opts then
      local main = loader.get_main(plugin)
      if main then
        require("lazy.core.util").walkmods(plugin.dir .. "/lua", function(mod)
          package.loaded[mod] = nil
        end)
        pcall(function()
          require(main).setup(spec.opts)
        end)
      end
    end
  end

  set_colorscheme(theme.colorscheme)
end

-- Omarchy rebuilds current/theme on every switch, so watch its parent folder
local function watch()
  if vim.fn.isdirectory(omarchy_dir) == 0 then
    return
  end
  local timer = assert(vim.uv.new_timer())
  local watcher = assert(vim.uv.new_fs_event())
  watcher:start(omarchy_dir, {}, function(_, filename)
    if filename ~= "theme" then
      return
    end
    -- One switch fires several events; act once things settle
    timer:stop()
    timer:start(300, 0, vim.schedule_wrap(reload))
  end)
end

-- Wavy underline for errors and warnings, keeping each theme's own colours
local function wavy_diagnostics()
  for _, level in ipairs({ "Error", "Warn", "Info", "Hint" }) do
    local group = "DiagnosticUnderline" .. level
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    hl.sp = hl.sp or vim.api.nvim_get_hl(0, { name = "Diagnostic" .. level, link = false }).fg
    hl.underline, hl.undercurl, hl.cterm = nil, true, { undercurl = true }
    vim.api.nvim_set_hl(0, group, hl)
  end
end

-- Called from init.lua once lazy.nvim has loaded the plugins
function M.setup()
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("wavy-diagnostics", { clear = true }),
    callback = wavy_diagnostics,
  })
  set_colorscheme(M.read().colorscheme)
  watch()
end

return M

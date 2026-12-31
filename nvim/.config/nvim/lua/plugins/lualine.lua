-- One status bar for the whole window, laid out like LazyVim's:
-- mode | branch | errors, file path        macro, git changes | position | clock

-- File path relative to the current folder, shortened to first/…/parent/name
local function path()
	local name = vim.fn.expand("%:~:.")
	local parts = vim.split(name, "/")
	if #parts > 3 then
		name = table.concat({ parts[1], "…", parts[#parts - 1], parts[#parts] }, "/")
	end
	name = name:gsub("%%", "%%%%") -- a literal % is special in the status bar
	return name .. (vim.bo.modified and " ●" or "") .. (vim.bo.readonly and " 󰌾" or "")
end

-- The current theme with see-through middle sections
local function theme()
	local colors = require("lualine.utils.loader").load_theme("auto")
	for _, mode in pairs(colors) do
		for _, section in ipairs({ "b", "c" }) do
			if mode[section] then
				mode[section].bg = "None"
			end
		end
	end
	return colors
end

return {
	"nvim-lualine/lualine.nvim",
	dependencies = { "nvim-tree/nvim-web-devicons" },
	config = function()
		vim.o.showmode = false -- the bar shows the mode already
		require("lualine").setup({
			options = {
				theme = theme,
				globalstatus = true,
				disabled_filetypes = { statusline = { "alpha" } },
			},
			sections = {
				lualine_a = { "mode" },
				lualine_b = { "branch" },
				lualine_c = {
					{
						"diagnostics",
						symbols = { error = " ", warn = " ", info = " ", hint = " " },
					},
					{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
					{ path, color = { gui = "bold" } },
				},
				lualine_x = {
					{
						function()
							return "recording @" .. vim.fn.reg_recording()
						end,
						cond = function()
							return vim.fn.reg_recording() ~= ""
						end,
						color = "Constant",
					},
					{
						"diff",
						symbols = { added = " ", modified = " ", removed = " " },
						source = function()
							local git = vim.b.gitsigns_status_dict
							return git and { added = git.added, modified = git.changed, removed = git.removed }
						end,
					},
				},
				lualine_y = {
					{ "progress", separator = " ", padding = { left = 1, right = 0 } },
					{ "location", padding = { left = 0, right = 1 } },
				},
				lualine_z = {
					function()
						return " " .. os.date("%R")
					end,
				},
			},
			extensions = { "neo-tree", "lazy", "fzf" },
		})
	end,
}

return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		"MunifTanjim/nui.nvim",
	},
	config = function()
		require("neo-tree").setup({
			window = {
				position = "left",
				mappings = {
					-- quick_jump defaults to <C-s>, which is the tmux prefix
					["<C-s>"] = "none",
					["J"] = {
						"quick_jump",
						config = {
							on_jump = "open_or_toggle",
							jump_labels = "jfkdlsahgnuvrbytmiceoxwpqz",
						},
					},
				},
			},
			filesystem = {
        -- hijack_netrw_behavior = "disabled",
				filtered_items = {
					visible = true,
					show_hidden_count = true,
					hide_dotfiles = false,
					hide_gitignored = true,
					hide_by_name = {
						-- '.git',
						-- '.DS_Store',
						-- 'thumbs.db',
					},
					never_show = {},
				},
			},
		})
		vim.keymap.set("n", "<leader>t", ":Neotree filesystem reveal left<CR>", {})
		vim.keymap.set("n", "<leader>bf", ":Neotree buffers reveal float<CR>", {})
	end,
}

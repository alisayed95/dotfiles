return {
	"nvim-neo-tree/neo-tree.nvim",
	branch = "v3.x",
	dependencies = {
		"nvim-lua/plenary.nvim",
		"nvim-tree/nvim-web-devicons",
		"MunifTanjim/nui.nvim",
	},
	config = function()
		local events = require("neo-tree.events")
		-- tell the language server about moves and renames, so imports get updated
		local function on_move(data)
			require("snacks").rename.on_rename_file(data.source, data.destination)
		end

		require("neo-tree").setup({
			open_files_do_not_replace_types = { "terminal", "Trouble", "trouble", "qf", "Outline" },
			event_handlers = {
				{ event = events.FILE_MOVED, handler = on_move },
				{ event = events.FILE_RENAMED, handler = on_move },
			},
			default_component_configs = {
				indent = {
					with_expanders = true,
					expander_collapsed = "",
					expander_expanded = "",
					expander_highlight = "NeoTreeExpander",
				},
				git_status = {
					symbols = { unstaged = "󰄱", staged = "󰱒" },
				},
			},
			window = {
				position = "left",
				mappings = {
					-- quick_jump defaults to <C-s>, which is the tmux prefix
					["<C-s>"] = "none",
					["<space>"] = "none", -- keep <leader> working inside the tree
					["l"] = "open",
					["h"] = "close_node",
					["Y"] = {
						function(state)
							vim.fn.setreg("+", state.tree:get_node():get_id(), "c")
						end,
						desc = "Copy path to clipboard",
					},
					["O"] = {
						function(state)
							vim.ui.open(state.tree:get_node().path)
						end,
						desc = "Open with system app",
					},
					["P"] = { "toggle_preview", config = { use_float = false } },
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
				bind_to_cwd = false,
				follow_current_file = { enabled = true },
				use_libuv_file_watcher = true,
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

		local function toggle(opts)
			return function()
				require("neo-tree.command").execute(vim.tbl_extend("force", { toggle = true }, opts()))
			end
		end
		vim.keymap.set("n", "<leader>e", toggle(function()
			return { dir = vim.fs.root(0, ".git") or vim.uv.cwd() }
		end), { desc = "File tree (project)" })
		vim.keymap.set("n", "<leader>ge", toggle(function()
			return { source = "git_status" }
		end), { desc = "Git changes tree" })
		vim.keymap.set("n", "<leader>be", toggle(function()
			return { source = "buffers" }
		end), { desc = "Buffer tree" })
		vim.keymap.set("n", "<leader>bf", "<cmd>Neotree buffers reveal float<cr>")
	end,
}

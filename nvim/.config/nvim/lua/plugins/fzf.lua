return {
	{
		"ibhagwan/fzf-lua",
		dependencies = { "nvim-tree/nvim-web-devicons" },
		config = function()
			-- calling `setup` is optional for customization
			require("fzf-lua").setup({})

			local fzf = require("fzf-lua")


			-- file group
			vim.keymap.set("n", "<leader>ff", fzf.files, { desc = "Find files" })
			vim.keymap.set("n", "<leader>fg", fzf.git_files, { desc = "Find files (git)" })
			vim.keymap.set("n", "<leader>fr", fzf.oldfiles, { desc = "Recent files" })
			vim.keymap.set("n", "<leader>fb", fzf.buffers, { desc = "Buffers" })
			vim.keymap.set("n", "<leader>fc", function()
				-- the config is symlinked from the dotfiles repo, so search the real folder
				fzf.files({ cwd = vim.fs.dirname(vim.uv.fs_realpath(vim.fn.stdpath("config") .. "/init.lua")) })
			end, { desc = "Find config file" })
			vim.keymap.set("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New file" })
			vim.keymap.set("n", "<leader>fe", "<leader>e", { remap = true, desc = "File tree (project)" })
			vim.keymap.set("n", "<leader><leader>", fzf.buffers, { desc = "[ ] find existing buffers" })

			-- search group
			vim.keymap.set("n", "<leader>/", fzf.live_grep, { desc = "Grep" })
			vim.keymap.set("n", "<leader>sw", fzf.grep_cword, { desc = "Word under cursor" })
			vim.keymap.set("x", "<leader>sw", fzf.grep_visual, { desc = "Selection" })
			vim.keymap.set("n", "<leader>st", function()
				fzf.grep({ search = "\\b(TODO|FIXME|FIX|HACK|BUG)\\b", no_esc = true })
			end, { desc = "Todo comments" })
			vim.keymap.set("n", "<leader>su", function() require("snacks").picker.undo() end, { desc = "Undo history" })
			vim.keymap.set("n", "<leader>si", function() require("snacks").picker.icons() end, { desc = "Icons" })
			vim.keymap.set("n", "<leader>sb", fzf.lines, { desc = "Lines in open buffers" })
			vim.keymap.set("n", "<leader>sB", fzf.lgrep_curbuf, { desc = "Grep this file" })
			vim.keymap.set("n", "<leader>sd", fzf.diagnostics_workspace, { desc = "Diagnostics (all)" })
			vim.keymap.set("n", "<leader>sD", fzf.diagnostics_document, { desc = "Diagnostics (this file)" })
			vim.keymap.set("n", "<leader>ss", fzf.lsp_document_symbols, { desc = "Symbols (this file)" })
			vim.keymap.set("n", "<leader>sS", fzf.lsp_live_workspace_symbols, { desc = "Symbols (project)" })
			vim.keymap.set("n", "<leader>sh", fzf.help_tags, { desc = "Help pages" })
			vim.keymap.set("n", "<leader>sk", fzf.keymaps, { desc = "Keymaps" })
			vim.keymap.set("n", "<leader>sc", fzf.command_history, { desc = "Command history" })
			vim.keymap.set("n", "<leader>sC", fzf.commands, { desc = "Commands" })
			vim.keymap.set("n", "<leader>s/", fzf.search_history, { desc = "Search history" })
			vim.keymap.set("n", "<leader>sm", fzf.marks, { desc = "Marks" })
			vim.keymap.set("n", "<leader>sj", fzf.jumps, { desc = "Jumps" })
			vim.keymap.set("n", "<leader>sq", fzf.quickfix, { desc = "Quickfix list" })
			vim.keymap.set("n", "<leader>sl", fzf.loclist, { desc = "Location list" })
			vim.keymap.set("n", "<leader>sM", fzf.manpages, { desc = "Man pages" })
			vim.keymap.set("n", "<leader>sH", fzf.highlights, { desc = "Highlight groups" })
			vim.keymap.set("n", "<leader>sa", fzf.autocmds, { desc = "Autocommands" })
			vim.keymap.set("n", "<leader>sr", fzf.resume, { desc = "Resume last search" })
			vim.keymap.set("n", "<leader>s.", fzf.oldfiles, { desc = '[s]earch recent files ("." for repeat)' })

			-- git group
			vim.keymap.set("n", "<leader>gs", fzf.git_status, { desc = "Status" })
			vim.keymap.set("n", "<leader>gl", fzf.git_commits, { desc = "Log" })
			vim.keymap.set("n", "<leader>gf", fzf.git_bcommits, { desc = "Current file history" })
			vim.keymap.set("n", "<leader>gd", fzf.git_diff, { desc = "Diff (files)" })
			vim.keymap.set("n", "<leader>gS", fzf.git_stash, { desc = "Stash" })
			vim.keymap.set({ "n", "x" }, "<leader>gB", function() require("snacks").gitbrowse() end, { desc = "Open in browser" })
			if vim.fn.executable("lazygit") == 1 then
				vim.keymap.set("n", "<leader>gg", function() require("snacks").lazygit() end, { desc = "Lazygit" })
			end

		end,
	},
}

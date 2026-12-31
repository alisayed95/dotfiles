return {
	"lewis6991/gitsigns.nvim",
	config = function()
		require("gitsigns").setup({
			on_attach = function(buffer)
				local gs = require("gitsigns")
				local function map(mode, keys, action, desc)
					vim.keymap.set(mode, keys, action, { buffer = buffer, desc = desc, silent = true })
				end

				map("n", "]h", function() gs.nav_hunk("next") end, "Next hunk")
				map("n", "[h", function() gs.nav_hunk("prev") end, "Previous hunk")
				map("n", "<leader>ghs", gs.stage_hunk, "Stage/unstage hunk")
				map("n", "<leader>ghr", gs.reset_hunk, "Reset hunk")
				map("x", "<leader>ghs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage/unstage selection")
				map("x", "<leader>ghr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset selection")
				map("n", "<leader>ghS", gs.stage_buffer, "Stage file")
				map("n", "<leader>ghR", gs.reset_buffer, "Reset file")
				map("n", "<leader>ghp", gs.preview_hunk_inline, "Preview hunk inline")
				map("n", "<leader>ghb", function() gs.blame_line({ full = true }) end, "Blame line")
				map("n", "<leader>ghB", function() gs.blame() end, "Blame file")
				map("n", "<leader>ghd", gs.diffthis, "Diff file")
			end,
		})
		vim.keymap.set("n", "<leader>gp", "<cmd>Gitsigns preview_hunk<cr>")
		vim.keymap.set("n", "<leader>gb", "<cmd>Gitsigns toggle_current_line_blame<cr>")
	end,
}

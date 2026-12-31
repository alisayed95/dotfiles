return {
	{
		"williamboman/mason.nvim",
		config = function()
			require("mason").setup()
			vim.keymap.set("n", "<leader>cm", "<cmd>Mason<cr>", { desc = "Mason" })
			vim.keymap.set("n", "<leader>cl", "<cmd>checkhealth vim.lsp<cr>", { desc = "LSP info" })
		end,
	},
	{
		"williamboman/mason-lspconfig.nvim",
		lazy = false,
		opts = {
			auto_install = true,
			-- servers are enabled by vim.lsp.enable() below; enabling them here too attaches duplicates
			automatic_enable = false,
		},
	},
	{
		"neovim/nvim-lspconfig",
		config = function()
			-- show errors at the end of the line, worst first, with icons in the gutter
			vim.diagnostic.config({
				underline = true,
				update_in_insert = false,
				severity_sort = true,
				virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = " ",
						[vim.diagnostic.severity.WARN] = " ",
						[vim.diagnostic.severity.HINT] = " ",
						[vim.diagnostic.severity.INFO] = " ",
					},
				},
			})

			-- server defaults (cmd, filetypes, root) come from nvim-lspconfig's lsp/*.lua
			vim.lsp.config("*", {
				capabilities = require("cmp_nvim_lsp").default_capabilities(),
			})
			vim.lsp.config("rust_analyzer", {
				settings = {
					["rust-analyzer"] = {
						check = { command = "clippy" },
					},
				},
			})
			vim.lsp.enable({
				"lua_ls",
				"html",
				"tsc",
				"pyright",
				"gopls",
				"kotlin_lsp",
				"rust_analyzer",
			})
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
				callback = function(event)
					local map = function(keys, func, desc)
						vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
					end

					local fzf = require("fzf-lua")
					map("gd",fzf.lsp_definitions, "[G]oto [D]efinition")
					-- nowait: Neovim has its own grn, gra, grr... so gr would pause for a second
					vim.keymap.set("n", "gr", fzf.lsp_references, { buffer = event.buf, nowait = true, desc = "LSP: [G]oto [R]eferences" })
					map("gI", fzf.lsp_implementations, "[G]oto [I]mplementation")
					vim.keymap.set({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, { buffer = event.buf, desc = "Code action" })
					map("<leader>cA", function()
						vim.lsp.buf.code_action({ context = { only = { "source" }, diagnostics = {} } })
					end, "Source action")
					map("<leader>cr", vim.lsp.buf.rename, "Rename symbol")
					map("<leader>cR", function()
						require("snacks").rename.rename_file()
					end, "Rename file")
					map("<leader>cc", vim.lsp.codelens.run, "Run codelens")
					map("<leader>cs", fzf.lsp_document_symbols, "Symbols in file")
					map("K", vim.lsp.buf.hover, "Hover Documentation")
					map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
					local client = vim.lsp.get_client_by_id(event.data.client_id)
					if client and client.server_capabilities.documentHighlightProvider then
						vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
							buffer = event.buf,
							callback = vim.lsp.buf.document_highlight,
						})

						vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
							buffer = event.buf,
							callback = vim.lsp.buf.clear_references,
						})
					end
				end,
			})
		end,
	},
}

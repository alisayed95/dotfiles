-- Floating command line, plus popup messages instead of the bottom row
return {
  "folke/noice.nvim",
  event = "VeryLazy",
  dependencies = { "MunifTanjim/nui.nvim" },
  opts = {
    lsp = {
      override = {
        ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
        ["vim.lsp.util.stylize_markdown"] = true,
        ["cmp.entry.get_documentation"] = true,
      },
    },
    presets = {
      bottom_search = true, -- keep / and ? at the bottom
      command_palette = true, -- float : near the top, with its completion menu
      long_message_to_split = true,
    },
  },
}

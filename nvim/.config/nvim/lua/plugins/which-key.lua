-- Shows the available keybindings in a popup after you press <leader> (or any
-- other prefix) and pause
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    preset = "helix", -- vertical list in the bottom-right corner, like LazyVim
    spec = {
      { "<leader>b", group = "buffers" },
      { "<leader>c", group = "code", mode = { "n", "x" } },
      { "<leader>f", group = "file/find" },
      { "<leader>g", group = "git", mode = { "n", "x" } },
      { "<leader>gh", group = "hunks", mode = { "n", "x" } },
      { "<leader>s", group = "search", mode = { "n", "x" } },
      { "<leader>y", group = "yank", mode = "n" },
      { "<leader>a", group = "ai", mode = "x" },
      { "g", group = "goto" },
      { "[", group = "prev" },
      { "]", group = "next" },
      { "z", group = "fold" },

      -- names for mappings defined elsewhere without a description
      { "<leader>bf", desc = "Buffer list (float)" },
      { "<leader>gp", desc = "Preview hunk" },
      { "<leader>gb", desc = "Toggle line blame" },
    },
  },
  keys = {
    {
      "<leader>?",
      function()
        require("which-key").show({ global = false })
      end,
      desc = "Buffer keymaps",
    },
  },
}

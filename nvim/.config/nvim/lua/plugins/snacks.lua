-- Indent guides, with the block around the cursor highlighted.
-- snacks.nvim bundles many features; only the ones enabled here are active.
return {
  "folke/snacks.nvim",
  lazy = false,
  priority = 1000,
  opts = {
    indent = { enabled = true },
  },
}

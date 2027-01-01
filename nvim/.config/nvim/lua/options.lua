vim.cmd("set expandtab")
vim.cmd("set tabstop=2")
vim.cmd("set softtabstop=2")
vim.cmd("set shiftwidth=2")
vim.opt.scrolloff = 8
vim.opt.nu = true
vim.opt.relativenumber = true
vim.opt.updatetime = 100
vim.g.mapleader = " "

-- Move the selected lines. Runs the command directly instead of typing ":",
-- which would flash the floating command line.
local function move_selection(target)
  return function()
    vim.cmd("normal! \27") -- leave visual mode so '< and '> are set
    pcall(vim.cmd, "'<,'>move " .. target) -- fails harmlessly at the top or bottom
    vim.cmd("normal! gv=gv")
  end
end
vim.keymap.set("x", "J", move_selection("'>+1"), { desc = "Move selection down" })
vim.keymap.set("x", "K", move_selection("'<-2"), { desc = "Move selection up" })

vim.keymap.set("n", "<leader>yp", function()
  vim.fn.setreg("+", vim.fn.expand("%:p:."))
end, {desc= 'Copy file path'})

vim.keymap.set("v", "<leader>av", function()
  local from, to = vim.fn.getpos("v"), vim.fn.getpos(".")
  local lines = vim.fn.getregion(from, to, { type = vim.fn.mode() })
  local first, last = math.min(from[2], to[2]), math.max(from[2], to[2])
  local location = vim.fn.expand("%:p:.") .. ":" .. first .. (last > first and "-" .. last or "")
  vim.fn.setreg("+", table.concat({ location, "```" .. vim.bo.filetype, table.concat(lines, "\n"), "```" }, "\n"))
  vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
end, {desc= 'Copy selection for opencode'})

vim.keymap.set("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Show diagnostic" })

vim.keymap.set("x", "<leader>y", '"+y', { desc = "Copy selection to clipboard" })

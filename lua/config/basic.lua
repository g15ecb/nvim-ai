-- this is the first file loaded BEFORE lazy.nvim
-- categories:
--   wo is window scoped options
--   bo is buffer scoped options
--   o is general scope options

--vim.keymap.del('n', ',')  -- Normal mode
--vim.keymap.del('v', ',')  -- Visual mode
--vim.keymap.del('i', ',')  -- Insert mode

vim.g.mapleader = ";"
vim.g.maplocalleader = ";"
--vim.g.maplocalleader = "\\"

-- Set global options
local opt = vim.opt
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.autoindent = true
opt.cindent = true
opt.number = true
opt.hidden = true
opt.termguicolors = true
opt.background = "dark"
opt.cursorline = true
opt.signcolumn = "yes"
opt.syntax = "on"

-- Automatically reload files when they change on disk
opt.autoread = true
vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "CursorHold", "CursorHoldI" }, {
  pattern = "*",
  callback = function()
    if vim.fn.mode() ~= "c" then
      vim.cmd("checktime")
    end
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "java" },
  callback = function()
    vim.opt_local.expandtab = true
    vim.opt_local.shiftwidth = 2
    vim.opt_local.tabstop = 2
    vim.opt_local.softtabstop = 2
  end,
})

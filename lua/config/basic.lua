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
vim.bo.ts = 2
vim.bo.sw = 2
vim.bo.et = true
vim.bo.syntax = "true"
vim.bo.ai = true
vim.bo.cindent = true
vim.wo.number = true
vim.o.hidden = true
vim.o.termguicolors = true
vim.o.background = "dark"
vim.o.cursorline = true
--set directory^=$HOME/swap
--highlight clear CursorLine
--highlight clear SignColumn " make the gutter same colour as lines
--set colorcolumn=100
vim.opt.signcolumn = "yes"

vim.filetype.add({
	extension = {
		mojo = "mojo",
	},
})

-- Automatically reload files when they change on disk
vim.o.autoread = true
vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "CursorHold", "CursorHoldI" }, {
	pattern = "*",
	command = "if mode() != 'c' | checktime | endif",
})

-- Optional: Add a notification when a file is reloaded
vim.api.nvim_create_autocmd({ "FileChangedShellPost" }, {
	pattern = "*",
	command = 'echohl WarningMsg | echo "File changed on disk. Buffer reloaded." | echohl None',
})

-- Keep OCaml, Gleam, and Java buffers on a 2-space indent regardless of ftplugin defaults
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "ocaml", "ocamlinterface", "gleam", "java" },
	callback = function()
		vim.opt_local.expandtab = true
		vim.opt_local.shiftwidth = 2
		vim.opt_local.tabstop = 2
		vim.opt_local.softtabstop = 2
	end,
})

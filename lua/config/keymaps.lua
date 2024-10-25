-- basics
vim.keymap.set("n", "<leader>w", ":w<CR>", { desc = "Save" })
vim.keymap.set("n", "<leader>o", ":only<CR>", { desc = "Other window" })
vim.keymap.set("n", "<leader>d", ":bd<CR>", { desc = "Delete" })
vim.keymap.set("n", "<C-j>", ":wincmd j<CR>", { desc = "Move down" })
vim.keymap.set("n", "<C-k>", ":wincmd k<CR>", { desc = "Move up" })

vim.keymap.set('n', '<space>e', vim.diagnostic.open_float,
  { noremap = true, silent = true, desc = "Open diagnostic float" })
vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, { noremap = true, silent = true, desc = "Diagnostic previous" })
vim.keymap.set('n', ']d', vim.diagnostic.goto_next, { noremap = true, silent = true, desc = "Diagnostic next" })
vim.keymap.set('n', '<space>q', vim.diagnostic.setloclist,
  { noremap = true, silent = true, desc = "Diagnostic show locations" })

-- telescope
vim.keymap.set("n", "<leader>b", function()
  require('telescope.builtin').buffers()
end, { desc = "Show Buffers" })

vim.keymap.set("n", "<leader>f", function()
  require('telescope.builtin').find_files()
end, { desc = "Find Files" })

vim.keymap.set("n", "<leader>fg", function()
  require('telescope.builtin').live_grep()
end, { desc = "Live Grep" })

vim.keymap.set("n", "t", function()
  require("neotest").run.run()
end, { desc = "Run tests" })

-- lsp
vim.keymap.set("n", "ls", function()
  require('telescope.builtin').lsp_document_symbols()
end, { desc = "Show symbols" })

vim.keymap.set("n", "lw", function()
  require('telescope.builtin').lsp_dynamic_workspace_symbols()
end, { desc = "Show workspace symbols" })

vim.keymap.set("n", "li", function()
  require('telescope.builtin').lsp_incoming_calls()
end, { desc = "Show incoming calls" })

vim.keymap.set("n", "lo", function()
  require('telescope.builtin').lsp_outgoing_calls()
end, { desc = "Show outgoing calls" })

vim.keymap.set("n", "lr", function()
  require('telescope.builtin').lsp_references()
end, { desc = "Show references" })

vim.keymap.set("n", "pd", ":Lspsaga peek_definition<CR>", { desc = "Peek definition" })

vim.keymap.set("n", "gd", function()
  require('telescope.builtin').lsp_definitions()
end, { desc = "Go to definition" })

vim.keymap.set("n", "gi", function()
  require('telescope.builtin').lsp_implementations()
end, { desc = "Go to implementation" })

vim.keymap.set("n", "lf", ":Lspsaga finder<CR>", { desc = "Lspsaga Finder" })
vim.keymap.set("n", "lo", ":Lspsaga outline<CR>", { desc = "Lspsaga Outline" })

-- a lua version of copilot is used which has nvim cmp integration, see copilot.lua
-- copilot
-- there's some conflict with nvim-cmp, so see cmp.lua for the other part
-- https://github.com/hrsh7th/nvim-cmp/blob/b16e5bcf1d8fd466c289eab2472d064bcd7bab5d/doc/cmp.txt#L830-L852
--vim.g.copilot_no_tab_map = true
--vim.keymap.set(
--	"i",
--	"<Plug>(vimrc:copilot-dummy-map)",
--	'copilot#Accept("")',
--	{ silent = true, expr = true, desc = "Copilot dummy accept" }
--)

vim.keymap.set("n", "cc", ":CopilotChatExplain<CR>", { desc = "Copilot Chat Explain" })
vim.keymap.set("x", "e", ":CopilotChatExplain<CR>", { desc = "Copilot Chat Explain Selection" })
vim.keymap.set("n", "co", ":CopilotChatOpen<CR>", { desc = "Copilot Chat Open" })

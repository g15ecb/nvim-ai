-- basics
vim.keymap.set("n", "<leader>w", ":w<CR>", { desc = "Save" })
vim.keymap.set("n", "<leader>o", ":only<CR>", { desc = "Other window" })
vim.keymap.set("n", "<leader>d", ":bd<CR>", { desc = "Delete" })
vim.keymap.set("n", "<leader>t", ":Lspsaga term_toggle<CR>", { desc = "Term toggle" })
vim.keymap.set("n", "<C-j>", ":wincmd j<CR>", { desc = "Move down" })
vim.keymap.set("n", "<C-k>", ":wincmd k<CR>", { desc = "Move up" })
vim.keymap.set("n", "q", "<Nop>", { desc = "Disable recording" })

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

vim.keymap.set("n", "r", function()
  require("neotest").run.run()
end, { desc = "Run tests" })

-- lsp
vim.keymap.set("n", ",s", function()
  require('telescope.builtin').lsp_document_symbols()
end, { desc = "Show symbols" })

vim.keymap.set("n", ",w", function()
  require('telescope.builtin').lsp_dynamic_workspace_symbols()
end, { desc = "Show workspace symbols" })

vim.keymap.set("n", ",i", function()
  require('telescope.builtin').lsp_incoming_calls()
end, { desc = "Show incoming calls" })

vim.keymap.set("n", ",o", function()
  require('telescope.builtin').lsp_outgoing_calls()
end, { desc = "Show outgoing calls" })

vim.keymap.set("n", ",r", function()
  require('telescope.builtin').lsp_references()
end, { desc = "Show references" })

vim.keymap.set("n", "pd", ":Lspsaga peek_definition<CR>", { desc = "Peek definition" })

vim.keymap.set("n", "gd", function()
  require('telescope.builtin').lsp_definitions()
end, { desc = "Go to definition" })

vim.keymap.set("n", "gi", function()
  require('telescope.builtin').lsp_implementations()
end, { desc = "Go to implementation" })

vim.keymap.set("n", ",f", ":Lspsaga finder<CR>", { desc = "Lspsaga Finder" })
vim.keymap.set("n", ",o", ":Lspsaga outline<CR>", { desc = "Lspsaga Outline" })

vim.keymap.set("n", ",c", function()
  require('neogit').open()
end, { desc = "Git status" })

vim.keymap.set("n", "cc", ":CopilotChatExplain<CR>", { desc = "Copilot Chat Explain" })
vim.keymap.set("x", "e", ":CopilotChatExplain<CR>", { desc = "Copilot Chat Explain Selection" })
vim.keymap.set("n", "co", ":CopilotChatOpen<CR>", { desc = "Copilot Chat Open" })

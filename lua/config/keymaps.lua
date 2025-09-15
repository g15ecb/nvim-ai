-- basics
vim.keymap.set("n", "<leader>w", ":w<CR>", { desc = "Save" })
vim.keymap.set("n", "<leader>o", ":only<CR>", { desc = "Other window" })
vim.keymap.set("n", "<leader>d", ":bd<CR>", { desc = "Delete" })
vim.keymap.set("n", "<C-j>", ":wincmd j<CR>", { desc = "Move down" })
vim.keymap.set("n", "<C-k>", ":wincmd k<CR>", { desc = "Move up" })
vim.keymap.set("n", "q", "<Nop>", { desc = "Disable recording" })

-- telescope
vim.keymap.set("n", "<leader>b", function()
	require('telescope.builtin').buffers()
end, { desc = "Show Buffers" })

-- Prefer git_files (fast), fallback to find_files
vim.keymap.set("n", "<leader>f", function()
  local builtin = require('telescope.builtin')
  local ok = pcall(builtin.git_files, { show_untracked = true })
  if not ok then
    builtin.find_files()
  end
end, { desc = "Project Files" })

vim.keymap.set("n", "<leader>g", function()
	require('telescope.builtin').live_grep()
end, { desc = "Live Grep" })

vim.keymap.set("n", "gl", function()
	require('telescope.builtin').treesitter()
end, { desc = "Live Grep" })

--vim.keymap.set("n", "gl", ":Treesitter ", { desc = "Disable recording" })

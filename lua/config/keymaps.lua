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
  local builtin = require('telescope.builtin')
  local bufnr = vim.api.nvim_get_current_buf()
  local has_lsp = false

  if vim.lsp.get_clients then
    has_lsp = #vim.lsp.get_clients({ bufnr = bufnr }) > 0
  elseif vim.lsp.get_active_clients then
    has_lsp = #vim.lsp.get_active_clients({ bufnr = bufnr }) > 0
  end

  if has_lsp and builtin.lsp_document_symbols then
    builtin.lsp_document_symbols()
  else
    builtin.treesitter()
  end
end, { desc = "Document Symbols" })

vim.keymap.set("n", "gk", function()
  local builtin = require('telescope.builtin')
  local bufnr = vim.api.nvim_get_current_buf()
  local has_lsp = false

  if vim.lsp.get_clients then
    has_lsp = #vim.lsp.get_clients({ bufnr = bufnr }) > 0
  elseif vim.lsp.get_active_clients then
    has_lsp = #vim.lsp.get_active_clients({ bufnr = bufnr }) > 0
  end

  if has_lsp and builtin.lsp_dynamic_workspace_symbols then
    builtin.lsp_dynamic_workspace_symbols({
      symbols = { "class", "struct", "interface", "type", "enum" },
    })
  elseif builtin.treesitter then
    builtin.treesitter()
  else
    vim.notify("No LSP workspace symbols or Treesitter picker available", vim.log.levels.WARN)
  end
end, { desc = "Workspace Types" })

--vim.keymap.set("n", "gl", ":Treesitter ", { desc = "Disable recording" })

-- quick keymap search
vim.keymap.set("n", "<leader>?", function()
  require('telescope.builtin').keymaps()
end, { desc = "Search Keymaps" })

-- LSP buffer-local keymaps (single source of truth)
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),
  callback = function(args)
    local bufnr = args.buf
    local function map(mode, lhs, rhs, desc, opts)
      local o = vim.tbl_extend("force", { buffer = bufnr, desc = desc }, opts or {})
      vim.keymap.set(mode, lhs, rhs, o)
    end

    -- Navigation (Glance where applicable)
    map("n", "gd", function() require('glance').open('definitions') end,        "LSP: Peek Definitions",       { nowait = true })
    map("n", "gr", function() require('glance').open('references') end,         "LSP: Peek References",        { nowait = true })
    map("n", "gi", function() require('glance').open('implementations') end,    "LSP: Peek Implementations",   { nowait = true })
    map("n", "gy", function() require('glance').open('type_definitions') end,   "LSP: Peek Type Definitions",  { nowait = true })
    map("n", "gh", function() require('telescope.builtin').lsp_incoming_calls() end, "LSP: Incoming Calls")
    map("n", "gD", vim.lsp.buf.declaration,                                      "LSP: Goto Declaration",       { nowait = true })

    -- Info/actions
    map("n", "H",  vim.lsp.buf.hover,               "LSP: Hover")
    map("n", "<leader>rn", vim.lsp.buf.rename,      "LSP: Rename Symbol")
    map({"n","v"}, "<leader>ca", vim.lsp.buf.code_action, "LSP: Code Action")

    -- Diagnostics
    map("n", "[d", vim.diagnostic.goto_prev,        "LSP: Prev Diagnostic")
    map("n", "]d", vim.diagnostic.goto_next,        "LSP: Next Diagnostic")
    map("n", "<leader>e", vim.diagnostic.open_float, "LSP: Line Diagnostics")

    -- Formatting
    map("n", "<leader>lf", function() vim.lsp.buf.format({ async = true }) end, "LSP: Format Buffer")
  end,
})

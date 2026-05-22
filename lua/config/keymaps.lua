local function format_with_lsp(range, config)
  config = config or {}
  local bufnr = config.bufnr or vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({
    bufnr = bufnr,
    method = range and "textDocument/rangeFormatting" or "textDocument/formatting",
  })

  if #clients == 0 then
    if not config.silent then
      local scope = range and "selection" or "buffer"
      vim.notify(("No LSP client supports %s formatting"):format(scope), vim.log.levels.WARN)
    end
    return
  end

  local opts = { async = false, bufnr = bufnr }
  if range then
    opts.range = range
  end

  local ok, err = pcall(vim.lsp.buf.format, opts)
  if not ok then
    vim.notify("Formatting failed: " .. err, vim.log.levels.ERROR)
  end
end

local function visual_lsp_range()
  local bufnr = vim.api.nvim_get_current_buf()
  local start_pos = vim.api.nvim_buf_get_mark(bufnr, "<")
  local end_pos = vim.api.nvim_buf_get_mark(bufnr, ">")

  local range = {
    start = { line = start_pos[1] - 1, character = start_pos[2] },
    ["end"] = { line = end_pos[1] - 1, character = end_pos[2] },
  }

  if
    range.start.line > range["end"].line
    or (range.start.line == range["end"].line and range.start.character > range["end"].character)
  then
    range.start, range["end"] = range["end"], range.start
  end

  return range
end

-- Basics
vim.keymap.set("n", "<leader>w", ":w<CR>", { desc = "Save" })
vim.keymap.set("n", "<leader>o", ":only<CR>", { desc = "Only window" })
vim.keymap.set("n", "<leader>d", ":bd<CR>", { desc = "Delete buffer" })
vim.keymap.set("n", "<C-j>", ":wincmd j<CR>", { desc = "Move down" })
vim.keymap.set("n", "<C-k>", ":wincmd k<CR>", { desc = "Move up" })
vim.keymap.set("n", "q", "<Nop>", { desc = "Disable recording" })

-- Files and search
vim.keymap.set("n", "<leader>e", function()
  require("mini.files").open(vim.api.nvim_buf_get_name(0), true)
end, { desc = "File explorer" })

vim.keymap.set("n", "<leader>b", function()
  require("telescope.builtin").buffers()
end, { desc = "Buffers" })

vim.keymap.set("n", "<leader>f", function()
  local builtin = require("telescope.builtin")
  local ok = pcall(builtin.git_files, { show_untracked = true })
  if not ok then
    builtin.find_files()
  end
end, { desc = "Project files" })

vim.keymap.set("n", "<leader>g", function()
  require("telescope.builtin").live_grep()
end, { desc = "Live grep" })

vim.keymap.set("n", "<leader>h", function()
  require("telescope.builtin").grep_string({ search = vim.fn.expand("<cword>") })
end, { desc = "Grep word" })

vim.keymap.set("n", "<leader>?", function()
  require("telescope.builtin").keymaps()
end, { desc = "Search keymaps" })

-- Symbols
vim.keymap.set("n", "gl", function()
  require("telescope.builtin").lsp_document_symbols()
end, { desc = "Document symbols" })

vim.keymap.set("n", "gk", function()
  require("telescope.builtin").lsp_dynamic_workspace_symbols({
    symbols = { "class", "struct", "interface", "type", "enum" },
  })
end, { desc = "Workspace types" })

-- Formatting
vim.keymap.set("n", "<leader>F", function()
  format_with_lsp()
end, { desc = "Format buffer" })

vim.keymap.set("v", "<leader>F", function()
  local range = visual_lsp_range()
  vim.cmd("normal! <Esc>")
  format_with_lsp(range)
end, { desc = "Format selection" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),
  callback = function(args)
    local bufnr = args.buf
    local function map(mode, lhs, rhs, desc, opts)
      local options = vim.tbl_extend("force", { buffer = bufnr, desc = desc }, opts or {})
      vim.keymap.set(mode, lhs, rhs, options)
    end

    map("n", "gd", require("telescope.builtin").lsp_definitions, "LSP: Definitions")
    map("n", "gr", require("telescope.builtin").lsp_references, "LSP: References")
    map("n", "gi", require("telescope.builtin").lsp_implementations, "LSP: Implementations")
    map("n", "gy", require("telescope.builtin").lsp_type_definitions, "LSP: Type definitions")
    map("n", "gh", require("telescope.builtin").lsp_incoming_calls, "LSP: Incoming calls")
    map("n", "gD", vim.lsp.buf.declaration, "LSP: Declaration")

    map("n", "H", vim.lsp.buf.hover, "LSP: Hover")
    map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: Rename")
    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "LSP: Code action")

    map("n", "[d", function()
      vim.diagnostic.jump({ count = -1 })
    end, "LSP: Previous diagnostic")
    map("n", "]d", function()
      vim.diagnostic.jump({ count = 1 })
    end, "LSP: Next diagnostic")
    map("n", "<leader>xl", vim.diagnostic.open_float, "LSP: Line diagnostics")
    map("n", "<leader>xd", function()
      require("telescope.builtin").diagnostics({ bufnr = 0 })
    end, "LSP: Document diagnostics")
    map("n", "<leader>xw", require("telescope.builtin").diagnostics, "LSP: Workspace diagnostics")

    map("n", "<leader>lf", function()
      format_with_lsp()
    end, "LSP: Format buffer")
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("LspFormatOnSave", { clear = true }),
  pattern = { "*.rs", "*.lua", "*.py", "*.c", "*.cpp", "*.h", "*.ts" },
  callback = function(args)
    format_with_lsp(nil, { bufnr = args.buf, silent = true })
  end,
})

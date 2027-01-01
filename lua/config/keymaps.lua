local lsp_format = require("config.lsp_format")

-- Basics
vim.keymap.set("n", "<leader>w", "<cmd>w<cr>", { desc = "Save" })
vim.keymap.set("n", "<leader>o", "<cmd>only<cr>", { desc = "Only window" })
vim.keymap.set("n", "<leader>d", function()
  require("mini.bufremove").delete()
end, { desc = "Delete buffer" })
vim.keymap.set("n", "<C-j>", "<cmd>wincmd j<cr>", { desc = "Move down" })
vim.keymap.set("n", "<C-k>", "<cmd>wincmd k<cr>", { desc = "Move up" })
vim.keymap.set("n", "q", "<Nop>", { desc = "Disable recording" })

-- Files and search
vim.keymap.set("n", "<leader>e", function()
  require("mini.files").open(vim.api.nvim_buf_get_name(0), true)
end, { desc = "File explorer" })

vim.keymap.set("n", "<leader>b", function()
  Snacks.picker.buffers()
end, { desc = "Buffers" })

vim.keymap.set("n", "<leader>f", function()
  if Snacks.git.get_root() then
    Snacks.picker.git_files()
  else
    Snacks.picker.files()
  end
end, { desc = "Project files" })

vim.keymap.set("n", "<leader>g", function()
  Snacks.picker.grep()
end, { desc = "Live grep" })

-- Not <leader>h: that prefix belongs to gitsigns (<leader>hs, <leader>hr, ...).
vim.keymap.set("n", "<leader>G", function()
  Snacks.picker.grep_word()
end, { desc = "Grep word" })

vim.keymap.set("n", "<leader>?", function()
  Snacks.picker.keymaps()
end, { desc = "Search keymaps" })

-- CodeGraph
local function codegraph(key, command, desc)
  vim.keymap.set("n", "<leader>c" .. key, function()
    require("config.codegraph").open(command)
  end, { desc = "CodeGraph: " .. desc })
end

codegraph("e", "explore", "Explore symbol")
codegraph("c", "callers", "Find callers")
codegraph("i", "impact", "Show impact")
codegraph("q", "query", "Ask a question")
codegraph("s", "status", "Index status")

-- Symbols
vim.keymap.set("n", "gl", function()
  local has_symbol_client = false
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    if client:supports_method("textDocument/documentSymbol", 0) then
      has_symbol_client = true
      break
    end
  end

  if has_symbol_client then
    Snacks.picker.lsp_symbols()
  else
    Snacks.picker.treesitter({
      filter = {
        default = { "Class", "Enum", "Field", "Function", "Method", "Namespace", "Struct", "Trait" },
        markdown = true,
        help = true,
      },
    })
  end
end, { desc = "Document symbols" })

vim.keymap.set("n", "gk", function()
  Snacks.picker.lsp_workspace_symbols({
    filter = { default = { "Class", "Struct", "Interface", "Enum", "TypeParameter" } },
  })
end, { desc = "Workspace types" })

-- Formatting
vim.keymap.set("n", "<leader>F", function()
  lsp_format.format()
end, { desc = "Format buffer" })

vim.keymap.set("v", "<leader>F", function()
  lsp_format.format_range()
end, { desc = "Format selection" })

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),
  callback = function(args)
    local bufnr = args.buf
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method("textDocument/inlayHint", bufnr) then
      vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
    end

    local function map(mode, lhs, rhs, desc, opts)
      local options = vim.tbl_extend("force", { buffer = bufnr, desc = desc }, opts or {})
      vim.keymap.set(mode, lhs, rhs, options)
    end

    -- gr* / gO are created by Neovim (grr references, grn rename, gra action,
    -- gri implementation, grt type definition). Do not map the gr prefix.
    map("n", "gd", Snacks.picker.lsp_definitions, "LSP: Definitions")
    map("n", "gi", Snacks.picker.lsp_implementations, "LSP: Implementations")
    map("n", "gy", Snacks.picker.lsp_type_definitions, "LSP: Type definitions")
    map("n", "gh", Snacks.picker.lsp_incoming_calls, "LSP: Incoming calls")
    map("n", "gD", vim.lsp.buf.declaration, "LSP: Declaration")

    map("n", "K", vim.lsp.buf.hover, "LSP: Hover")
    map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: Rename")
    map({ "n", "v" }, "<leader>ca", function()
      require("tiny-code-action").code_action()
    end, "LSP: Code action")

    map("n", "[d", function()
      vim.diagnostic.jump({ count = -1 })
    end, "LSP: Previous diagnostic")
    map("n", "]d", function()
      vim.diagnostic.jump({ count = 1 })
    end, "LSP: Next diagnostic")
    map("n", "<leader>xl", vim.diagnostic.open_float, "LSP: Line diagnostics")
    map("n", "<leader>xd", function()
      Snacks.picker.diagnostics_buffer()
    end, "LSP: Document diagnostics")
    map("n", "<leader>xw", Snacks.picker.diagnostics, "LSP: Workspace diagnostics")

    map("n", "<leader>lf", function()
      lsp_format.format()
    end, "LSP: Format buffer")
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("LspFormatOnSave", { clear = true }),
  callback = function(args)
    local ft = vim.bo[args.buf].filetype
    if ft == "rust" or ft == "lua" then
      lsp_format.format({ bufnr = args.buf, silent = true })
    end
  end,
})

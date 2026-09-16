local lsp_format = require("config.lsp_format")

-- Basics
vim.keymap.set("n", "<leader>w", ":w<CR>", { desc = "Save" })
vim.keymap.set("n", "<leader>o", ":only<CR>", { desc = "Only window" })
vim.keymap.set("n", "<leader>d", function ()
  require("mini.bufremove").delete()
end, { desc = "Delete buffer" })
vim.keymap.set("n", "<C-j>", ":wincmd j<CR>", { desc = "Move down" })
vim.keymap.set("n", "<C-k>", ":wincmd k<CR>", { desc = "Move up" })
vim.keymap.set("n", "q", "<Nop>", { desc = "Disable recording" })

-- Files and search
vim.keymap.set("n", "<leader>e", function ()
  require("mini.files").open(vim.api.nvim_buf_get_name(0), true)
end, { desc = "File explorer" }
)

vim.keymap.set("n", "<leader>b", function ()
  Snacks.picker.buffers()
end, { desc = "Buffers" }
)

vim.keymap.set("n", "<leader>f", function ()
  if Snacks.git.get_root() then
    Snacks.picker.git_files()
  else
    Snacks.picker.files()
  end
end, { desc = "Project files" }
)

vim.keymap.set("n", "<leader>g", function ()
  Snacks.picker.grep()
end, { desc = "Live grep" }
)

vim.keymap.set("n", "<leader>h", function ()
  Snacks.picker.grep_word()
end, { desc = "Grep word" }
)

vim.keymap.set("n", "<leader>?", function ()
  Snacks.picker.keymaps()
end, { desc = "Search keymaps" }
)

-- Symbols
vim.keymap.set("n", "gl", function ()
  local has_symbol_client = false
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    if client:supports_method("textDocument/documentSymbol") then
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
end, { desc = "Document symbols" }
)

vim.keymap.set("n", "gk", function ()
  Snacks.picker.lsp_workspace_symbols({
    filter = { default = { "Class", "Struct", "Interface", "Enum", "TypeParameter" } },
  })
end, { desc = "Workspace types" }
)

-- Formatting
vim.keymap.set("n", "<leader>F", function ()
  lsp_format.format()
end, { desc = "Format buffer" }
)

vim.keymap.set("v", "<leader>F", function ()
  lsp_format.format_range()
end, { desc = "Format selection" }
)

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),
  callback = function (args)
    local bufnr = args.buf
    local function map(mode, lhs, rhs, desc, opts)
      local options = vim.tbl_extend("force", { buffer = bufnr, desc = desc }, opts or {})
      vim.keymap.set(mode, lhs, rhs, options)
    end

    map("n", "gd", Snacks.picker.lsp_definitions, "LSP: Definitions")
    map("n", "gr", Snacks.picker.lsp_references, "LSP: References")
    map("n", "gi", Snacks.picker.lsp_implementations, "LSP: Implementations")
    map("n", "gy", Snacks.picker.lsp_type_definitions, "LSP: Type definitions")
    map("n", "gh", Snacks.picker.lsp_incoming_calls, "LSP: Incoming calls")
    map("n", "gD", vim.lsp.buf.declaration, "LSP: Declaration")

    map("n", "H", vim.lsp.buf.hover, "LSP: Hover")
    map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: Rename")
    map({ "n", "v" }, "<leader>ca", function()
      require("tiny-code-action").code_action()
    end, "LSP: Code action")

    map("n", "[d", function ()
      vim.diagnostic.jump({ count = -1 })
    end, "LSP: Previous diagnostic"
    )
    map("n", "]d", function ()
      vim.diagnostic.jump({ count = 1 })
    end, "LSP: Next diagnostic"
    )
    map("n", "<leader>xl", vim.diagnostic.open_float, "LSP: Line diagnostics")
    map("n", "<leader>xd", function ()
      Snacks.picker.diagnostics_buffer()
    end, "LSP: Document diagnostics"
    )
    map("n", "<leader>xw", Snacks.picker.diagnostics, "LSP: Workspace diagnostics")

    map("n", "<leader>lf", function ()
      lsp_format.format()
    end, "LSP: Format buffer"
    )
  end
})

vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("LspFormatOnSave", { clear = true }),
  pattern = { "*.rs", "*.lua", "*.py", "*.ml", "*.mli" },
  callback = function (args)
    lsp_format.format({ bufnr = args.buf, silent = true })
  end
})

return {
  "neovim/nvim-lspconfig",
  dependencies = {
    "williamboman/mason.nvim",
    "williamboman/mason-lspconfig.nvim",
    "saghen/blink.cmp",
    { "folke/lazydev.nvim", ft = "lua", opts = {} },
  },
  config = function()
    -- blink.cmp merges its capabilities into vim.lsp.config("*") on load.
    -- mason-lspconfig then enables installed servers. Do not vim.lsp.enable() again.
    vim.lsp.config("lua_ls", {
      settings = {
        Lua = {
          workspace = {
            checkThirdParty = false,
          },
          telemetry = { enable = false },
          hint = { enable = true },
        },
      },
    })

    vim.lsp.config("rust_analyzer", {
      settings = {
        ["rust-analyzer"] = {
          check = { command = "clippy" },
          cargo = { features = "all" },
          procMacro = { enable = true },
        },
      },
    })

    vim.lsp.config("gopls", {
      settings = {
        gopls = {
          staticcheck = true,
          usePlaceholders = false,
          analyses = { unusedparams = true, shadow = true },
          hints = {
            assignVariableTypes = true,
            compositeLiteralFields = true,
            constantValues = true,
            functionTypeParameters = true,
            parameterNames = true,
            rangeVariableTypes = true,
          },
        },
      },
    })

    -- Not managed by Mason; install quint-language-server separately.
    vim.lsp.config("quint", {
      cmd = { "quint-language-server", "--stdio" },
      filetypes = { "quint" },
      root_markers = { ".git" },
    })
    vim.lsp.enable("quint")

    require("mason-lspconfig").setup({
      ensure_installed = {
        "rust_analyzer",
        "lua_ls",
        "gopls",
      },
    })

    vim.diagnostic.config({
      virtual_text = { prefix = "●", spacing = 2 },
      severity_sort = true,
      float = { source = "if_many" },
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = " ",
          [vim.diagnostic.severity.WARN] = " ",
          [vim.diagnostic.severity.HINT] = " ",
          [vim.diagnostic.severity.INFO] = " ",
        },
      },
      underline = true,
      update_in_insert = false,
    })
  end,
}

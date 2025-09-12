return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
      { "folke/lazydev.nvim", ft = "lua", opts = {} },
    },
    config = function()
      -- mason: manage external LSP servers
      require("mason").setup()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          "pyright",
          "rust_analyzer",
          "gopls",
          "ts_ls",
        },
        automatic_installation = true,
      })

      local lspconfig = require("lspconfig")
      local capabilities = require("cmp_nvim_lsp").default_capabilities()
      -- Keep current completion engine without adding a snippet plugin
      -- by disabling LSP snippet completion items.
      if capabilities and capabilities.textDocument and capabilities.textDocument.completion and capabilities.textDocument.completion.completionItem then
        capabilities.textDocument.completion.completionItem.snippetSupport = false
      end

      -- Common on_attach: keymaps per-buffer when LSP starts
      local on_attach = function(_, bufnr)
        local map = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end
        map("n", "gd", vim.lsp.buf.definition, "LSP: Goto Definition")
        map("n", "gD", vim.lsp.buf.declaration, "LSP: Goto Declaration")
        map("n", "gr", vim.lsp.buf.references, "LSP: References")
        map("n", "gi", vim.lsp.buf.implementation, "LSP: Implementation")
        map("n", "K", vim.lsp.buf.hover, "LSP: Hover")
        map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: Rename Symbol")
        map({"n","v"}, "<leader>ca", vim.lsp.buf.code_action, "LSP: Code Action")
        map("n", "[d", vim.diagnostic.goto_prev, "LSP: Prev Diagnostic")
        map("n", "]d", vim.diagnostic.goto_next, "LSP: Next Diagnostic")
        map("n", "<leader>e", vim.diagnostic.open_float, "LSP: Line Diagnostics")
        map("n", "<leader>f", function() vim.lsp.buf.format({ async = true }) end, "LSP: Format Buffer")
      end

      -- Server-specific setups
      local servers = {
        lua_ls = {
          settings = {
            Lua = {
              workspace = {
                checkThirdParty = false,
              },
              telemetry = { enable = false },
              hint = { enable = true },
            },
          },
        },
        pyright = {},
        rust_analyzer = {},
        gopls = {},
        ts_ls = {},
      }

      for name, opts in pairs(servers) do
        opts.capabilities = capabilities
        opts.on_attach = on_attach
        lspconfig[name].setup(opts)
      end

      -- Diagnostics and UI polish
      local signs = { Error = " ", Warn = " ", Hint = " ", Info = " " }
      for type, icon in pairs(signs) do
        local hl = "DiagnosticSign" .. type
        vim.fn.sign_define(hl, { text = icon, texthl = hl, numhl = hl })
      end

      vim.diagnostic.config({
        virtual_text = { prefix = "●", spacing = 2 },
        severity_sort = true,
        float = { border = "rounded", source = "if_many" },
        signs = true,
        underline = true,
        update_in_insert = false,
      })

      local handlers = vim.lsp.handlers
      handlers["textDocument/hover"] = vim.lsp.with(handlers.hover, { border = "rounded" })
      handlers["textDocument/signatureHelp"] = vim.lsp.with(handlers.signature_help, { border = "rounded" })
    end,
  },
}

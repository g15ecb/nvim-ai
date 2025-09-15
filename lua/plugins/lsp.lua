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
      if vim.g.__lsp_setup_done then
        return
      end
      -- mason: manage external LSP servers
      require("mason").setup()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          "pyright",
          "rust_analyzer",
          "gopls",
          "ts_ls",
          "jdtls",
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
        local map_nw = function(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc, nowait = true })
        end
        map_nw("n", "gd", function() require('glance').open('definitions') end, "LSP: Peek Definitions")
        map_nw("n", "gD", vim.lsp.buf.declaration, "LSP: Goto Declaration")
        map_nw("n", "gr", function() require('glance').open('references') end, "LSP: Peek References")
        map_nw("n", "gi", function() require('glance').open('implementations') end, "LSP: Peek Implementations")
        map_nw("n", "gy", function() require('glance').open('type_definitions') end, "LSP: Peek Type Definitions")
        map("n", "H", vim.lsp.buf.hover, "LSP: Hover")
        map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: Rename Symbol")
        map({"n","v"}, "<leader>ca", vim.lsp.buf.code_action, "LSP: Code Action")
        map("n", "[d", vim.diagnostic.goto_prev, "LSP: Prev Diagnostic")
        map("n", "]d", vim.diagnostic.goto_next, "LSP: Next Diagnostic")
        map("n", "<leader>e", vim.diagnostic.open_float, "LSP: Line Diagnostics")
        map("n", "<leader>lf", function() vim.lsp.buf.format({ async = true }) end, "LSP: Format Buffer")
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

      -- Deduplicate same-name clients per buffer (prevents double diagnostics)
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("LspDedupe", { clear = true }),
        callback = function(args)
          local new_client = vim.lsp.get_client_by_id(args.data.client_id)
          if not new_client then return end
          local bufnr = args.buf
          local root = (new_client.config and new_client.config.root_dir) or ""
          local same = {}
          local clients = (vim.lsp.get_clients and vim.lsp.get_clients({ bufnr = bufnr }))
            or vim.lsp.get_active_clients({ bufnr = bufnr })
          for _, c in ipairs(clients or {}) do
            if c.id ~= new_client.id and c.name == new_client.name then
              local croot = (c.config and c.config.root_dir) or ""
              if croot == root then
                table.insert(same, c)
              end
            end
          end
          if #same > 0 then
            -- Keep the first existing, stop the newly attached duplicate
            vim.schedule(function()
              if new_client and not new_client.is_stopped() then
                new_client.stop()
              end
            end)
          end
        end,
      })

      vim.g.__lsp_setup_done = true

      -- Diagnostics and UI polish (avoid deprecated sign_define)
      vim.diagnostic.config({
        virtual_text = { prefix = "●", spacing = 2 },
        severity_sort = true,
        float = { border = "rounded", source = "if_many" },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = " ",
            [vim.diagnostic.severity.WARN]  = " ",
            [vim.diagnostic.severity.HINT]  = " ",
            [vim.diagnostic.severity.INFO]  = " ",
          },
        },
        underline = true,
        update_in_insert = false,
      })

      local handlers = vim.lsp.handlers
      handlers["textDocument/hover"] = vim.lsp.with(handlers.hover, { border = "rounded" })
      handlers["textDocument/signatureHelp"] = vim.lsp.with(handlers.signature_help, { border = "rounded" })
    end,
  },
}

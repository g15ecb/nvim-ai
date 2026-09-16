return {
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      { "folke/lazydev.nvim", ft = "lua", opts = {} }
    },
    config = function()
      if vim.g.__lsp_setup_done then
        return
      end

      require("mason-lspconfig").setup({
        ensure_installed = {
          "rust_analyzer",
          "lua_ls",
          "pyright",
          "zls"
        },
        automatic_installation = true
      })

      local capabilities = require("blink.cmp").get_lsp_capabilities()

      local servers = {
        lua_ls = {
          settings = {
            Lua = {
              workspace = {
                checkThirdParty = false
              },
              telemetry = { enable = false },
              hint = { enable = true }
            }
          }
        },
        basedpyright = {
          settings = {
            basedpyright = {
              analysis = {
                typeCheckingMode = "standard",
                autoImportCompletions = true,
                autoSearchPaths = true,
                diagnosticMode = "workspace"
                --stubPath = vim.fn.expand("~/.config/nvim/stubs")
              }
            }
          }
        },
        rust_analyzer = {
          settings = {
            ["rust-analyzer"] = {
              check = { command = "clippy" },
              cargo = { features = "all" },
              procMacro = { enable = true }
            }
          }
        },
        zls = {},
        ocamllsp = {},
        quint = {
          cmd = { "quint-language-server", "--stdio" },
          filetypes = { "quint" },
          root_markers = { ".git" }
        }
      }

      for name, opts in pairs(servers) do
        local server_opts = vim.tbl_deep_extend("force", {}, opts or {}, {
          capabilities = capabilities
        })
        vim.lsp.config(name, server_opts)
        vim.lsp.enable(name)
      end

      -- Deduplicate same-name clients per buffer (prevents double diagnostics)
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("LspDedupe", { clear = true }),
        callback = function(args)
          local new_client = vim.lsp.get_client_by_id(args.data.client_id)
          if not new_client then
            return
          end
          local bufnr = args.buf
          local root = (new_client.config and new_client.config.root_dir) or ""
          local same = {}
          local clients = vim.lsp.get_clients({ bufnr = bufnr })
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
        end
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
            [vim.diagnostic.severity.WARN] = " ",
            [vim.diagnostic.severity.HINT] = " ",
            [vim.diagnostic.severity.INFO] = " "
          }
        },
        underline = true,
        update_in_insert = false
      })
    end
  }
}

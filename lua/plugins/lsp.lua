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

    -- quint-language-server (0.21.0) reports documentSymbol end positions with
    -- bogus characters (e.g. character 51379 on a line containing only "}").
    -- vim.str_byteindex() errors on those, breaking the symbol picker. Clamp
    -- every position to the buffer before any caller sees the result. This
    -- wraps client:request rather than using `handlers` because pickers such
    -- as Snacks pass their own callback and bypass config handlers.
    local function clamp_symbol_ranges(symbols, bufnr, encoding)
      local line_count = vim.api.nvim_buf_line_count(bufnr)
      local function clamp(pos)
        if pos.line >= line_count then
          pos.line = line_count - 1
          pos.character = math.huge
        end
        local line = vim.api.nvim_buf_get_lines(bufnr, pos.line, pos.line + 1, false)[1] or ""
        pos.character = math.min(pos.character, vim.str_utfindex(line, encoding))
      end
      local function walk(list)
        for _, symbol in ipairs(list) do
          local range = symbol.range or (symbol.location and symbol.location.range)
          for _, r in ipairs({ range, symbol.selectionRange }) do
            clamp(r.start)
            clamp(r["end"])
          end
          walk(symbol.children or {})
        end
      end
      walk(symbols)
    end

    -- Not managed by Mason; install quint-language-server separately.
    vim.lsp.config("quint", {
      cmd = { "quint-language-server", "--stdio" },
      filetypes = { "quint" },
      root_markers = { ".git" },
      on_init = function(client)
        local request = client.request
        client.request = function(self, method, params, handler, bufnr)
          if method == "textDocument/documentSymbol" and handler then
            local inner = handler
            handler = function(err, result, ctx, config)
              local buf = vim.uri_to_bufnr(params.textDocument.uri)
              if type(result) == "table" and vim.api.nvim_buf_is_loaded(buf) then
                clamp_symbol_ranges(result, buf, self.offset_encoding)
              end
              return inner(err, result, ctx, config)
            end
          end
          return request(self, method, params, handler, bufnr)
        end
      end,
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

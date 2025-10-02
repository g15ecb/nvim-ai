return {
  "stevearc/conform.nvim",
  -- Load on very first use (keymap/autocmd below will trigger)
  opts = {
    -- LSP-free external formatters per filetype
    formatters_by_ft = {
      lua = { "stylua" },
      python = { "black" },
      sh = { "shfmt" },
      bash = { "shfmt" },
      zsh = { "shfmt" },
      -- prefer prettierd when available, fallback to prettier
      javascript = { "prettierd", "prettier" },
      typescript = { "prettierd", "prettier" },
      javascriptreact = { "prettierd", "prettier" },
      typescriptreact = { "prettierd", "prettier" },
      json = { "prettierd", "prettier" },
      css = { "prettierd", "prettier" },
      scss = { "prettierd", "prettier" },
      html = { "prettierd", "prettier" },
      -- For Markdown, force Prettier with width 100 and prose wrap
      markdown = { "prettier_md" },
      -- Go: try gofumpt or goimports if present, fallback to gofmt
      go = { "gofumpt", "goimports", "gofmt" },
      rust = { "rustfmt" },
      toml = { "taplo" },
      yaml = { "prettierd", "prettier" },
    },
    -- Custom formatter overrides/definitions
    formatters = {
      -- A dedicated Prettier variant for Markdown enforcing wrap at 100 cols
      prettier_md = {
        command = "prettier",
        args = {
          "--prose-wrap", "always",
          "--print-width", "100",
          "--stdin-filepath", "$FILENAME",
        },
        stdin = true,
      },
    },
    -- Only auto-format selected filetypes when saving
    format_on_save = function(bufnr)
      local ft = vim.bo[bufnr].filetype
      local allow = {
        ocaml = true,
        ocamlinterface = true,
      }
      if allow[ft] then
        return { lsp_fallback = true }
      end
      return false
    end,
  },
  keys = {
    -- Note: <leader>f is already used for Telescope files in your config.
    -- Using <leader>F (capital F) for formatting to avoid conflict.
    {
      "<leader>F",
      function()
        local started = vim.loop.hrtime()
        require("conform").format({ async = false, lsp_fallback = true, quiet = true }, function(err)
          if err then
            vim.notify("Format error: " .. err, vim.log.levels.ERROR, { title = "Conform" })
            return
          end
          local ms = math.floor((vim.loop.hrtime() - started) / 1e6)
          local ft = vim.bo.filetype or "?"
          vim.notify(("Formatted %s in %dms"):format(ft, ms), vim.log.levels.INFO, { title = "Conform" })
        end)
      end,
      mode = { "n", "v" },
      desc = "Format buffer/selection (Conform)",
    },
  },
}

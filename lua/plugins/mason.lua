return {
  {
    "williamboman/mason.nvim",
    build = ":MasonUpdate",
    opts = {
      ui = { border = "rounded" },
      log_level = vim.log.levels.WARN,
    },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    opts = {
      ensure_installed = {
        -- formatters used by conform.nvim
        "stylua",
        "black",
        "shfmt",
        "prettier",
        "prettierd",
        "taplo",
      },
      auto_update = false,
      run_on_start = true,
      start_delay = 100, -- ms
      debounce_hours = 24,
    },
  },
}


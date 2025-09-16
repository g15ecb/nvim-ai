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
        -- Go/Rust formatters below are provided by language toolchains.
        -- Mason can install gofumpt as an alternative to gofmt.
        "gofumpt",
        -- Note: rustfmt and gofmt come from rustup/go toolchains.
      },
      auto_update = false,
      run_on_start = true,
      start_delay = 100, -- ms
      debounce_hours = 24,
    },
  },
}


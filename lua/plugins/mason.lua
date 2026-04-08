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
        "jdtls",
        "lombok-nightly",
      },
      auto_update = false,
      run_on_start = true,
      start_delay = 100, -- ms
      debounce_hours = 24,
    },
  },
}

return {
  "williamboman/mason.nvim",
  build = ":MasonUpdate",
  opts = {
    ui = { border = "rounded" },
    log_level = vim.log.levels.WARN,
  },
}

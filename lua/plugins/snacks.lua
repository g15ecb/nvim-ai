return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    picker = {
      enabled = true,
      sources = {
        files = { layout = { preset = "ivy", preview = false } },
        git_files = { untracked = true, layout = { preset = "ivy", preview = false } },
        buffers = { layout = { preset = "ivy", preview = false } },
        grep = { layout = { preset = "ivy" } },
      },
    },
  },
}

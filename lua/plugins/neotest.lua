return {
  "nvim-neotest/neotest",
  config = function() -- need to use config vs. opts as the former is lazily done
    require("neotest").setup(
      {
        adapters = {
          require("neotest-python")
        }
      })
  end,
  dependencies = {
    "nvim-neotest/nvim-nio",
    "nvim-lua/plenary.nvim",
    "antoinemadec/FixCursorHold.nvim",
    "nvim-treesitter/nvim-treesitter",
    "nvim-neotest/neotest-python" -- this is an adapter for neotest
  }
}

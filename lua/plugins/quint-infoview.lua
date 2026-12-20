return {
  url = "git@gh:g15ecb/quint-infoview.nvim.git",
  name = "quint-infoview.nvim",
  main = "quint_infoview",
  ft = "quint",
  cmd = "QuintInfo",
  opts = {},
  keys = {
    { "<leader>li", "<cmd>QuintInfo<cr>", ft = "quint", desc = "Quint: Toggle infoview" },
    { "<leader>lr", "<cmd>QuintInfo run<cr>", ft = "quint", desc = "Quint: Run and test" },
    { "<leader>lv", "<cmd>QuintInfo verify<cr>", ft = "quint", desc = "Quint: Verify" },
  },
}

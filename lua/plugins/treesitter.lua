return {
  "nvim-treesitter/nvim-treesitter",
  event = { "BufReadPre", "BufNewFile" },
  config = function ()
    require("nvim-treesitter.configs").setup({
      ensure_installed = {
        "lua",
        "rust"
      },
      highlight = {
        enable = true
      },
      indent = {
        enable = true
      },
      auto_install = false
    })
  end,
  build = ":TSUpdate"
}

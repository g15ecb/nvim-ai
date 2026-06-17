return {
  "nvim-treesitter/nvim-treesitter",
  event = { "BufReadPre", "BufNewFile" },
  config = function ()
    require("nvim-treesitter.configs").setup({
      ensure_installed = {
        "lua",
        "python",
        "rust",
        "toml",
        "json",
        "yaml",
        "go"
      },
      highlight = {
        enable = true
      },
      indent = {
        enable = true
      },
      auto_install = true
    })
  end,
  build = ":TSUpdate"
}

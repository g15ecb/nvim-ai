return {
  "nvim-treesitter/nvim-treesitter",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    require("nvim-treesitter.configs").setup({
      ensure_installed = {
        "c",
        "lua",
        "vim",
        "vimdoc",
        "java",
        "javascript",
        "python",
        "rust",
        "cpp",
        "bash",
        "fish",
        "toml",
        "json",
        "yaml",
        "go",
        "typst",
        "typescript",
      },
      highlight = {
        enable = true,
      },
      indent = {
        enable = true,
      },
      auto_install = true,
    })
  end,
  build = ":TSUpdate",
}

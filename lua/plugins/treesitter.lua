return {
  "nvim-treesitter/nvim-treesitter",
  config = function()
    require("nvim-treesitter.configs").setup({
      ensure_installed = {
        "c",
        "lua",
        "vim",
        "vimdoc",
        "zig",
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
        "typst"
      }
    })
  end,
  build = ":TSUpdate"
}

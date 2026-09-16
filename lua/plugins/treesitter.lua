return {
  "nvim-treesitter/nvim-treesitter",
  event = { "BufReadPre", "BufNewFile" },
  config = function ()
    require("nvim-treesitter.configs").setup({
      ensure_installed = {
        "bash",
        "lua",
        "python",
        "rust",
        "ocaml",
        "ocaml_interface",
        "toml",
        "json",
        "yaml",
        "markdown",
        "markdown_inline",
        "query",
        "regex",
        "vim",
        "vimdoc"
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

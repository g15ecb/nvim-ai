return {
  "ellisonleao/gruvbox.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("GruvboxOverrides", { clear = true }),
      pattern = "gruvbox",
      callback = function()
        vim.api.nvim_set_hl(0, "Normal", { bg = "#191919" })
        vim.api.nvim_set_hl(0, "NormalNC", { bg = "#191919" })
        vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#282828" })
        vim.api.nvim_set_hl(0, "FloatBorder", { fg = "#665c54", bg = "#282828" })
      end,
    })

    vim.cmd.colorscheme("gruvbox")
  end,
}

--return { "ellisonleao/gruvbox.nvim", priority = 1000, config = true, opts = {} }

return {
  "ellisonleao/gruvbox.nvim",
  lazy = false,
  priority = 1000,
  config = function()
    require("gruvbox").setup({
      -- you can set contrast to "hard"/"soft"/"medium" here, but not needed for #191919
    })
    vim.cmd.colorscheme("gruvbox")

    -- Set background color to #191919
    vim.api.nvim_set_hl(0, "Normal", { bg = "#191919" })
    vim.api.nvim_set_hl(0, "NormalNC", { bg = "#191919" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "#282828" })
    vim.api.nvim_set_hl(0, "FloatBorder", { fg = "#665c54", bg = "#282828" })
  end,
}

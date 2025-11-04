return {
  "echasnovski/mini.nvim",
  version = false,
  config = function()
    -- Setup sessions
    require("mini.sessions").setup()

    -- Setup files explorer
    require("mini.files").setup({
      -- No specific options needed for a default setup
    })
  end,
}
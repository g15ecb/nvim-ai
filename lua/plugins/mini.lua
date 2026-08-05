return {
  "echasnovski/mini.nvim",
  version = false,
  config = function()
    -- Setup sessions
    require("mini.sessions").setup()

    -- Delete buffers without disrupting window layout
    require("mini.bufremove").setup()

    -- Setup files explorer
    require("mini.files").setup({
      -- No specific options needed for a default setup
    })

    -- Icon provider used by mini.files, snacks, lualine, etc.
    require("mini.icons").setup()
    require("mini.icons").mock_nvim_web_devicons()
  end,
}

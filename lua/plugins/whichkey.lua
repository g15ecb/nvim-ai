return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    plugins = { spelling = true },
    window = { border = "rounded" },
    layout = { align = "left" },
    show_help = true,
  },
  config = function(_, opts)
    local wk = require("which-key")
    wk.setup(opts)
    -- Use the newer API for adding groups and descriptions
    if wk.add then
      wk.add({
        { "<leader>x", group = "Diagnostics" }, -- Trouble (xx/xd/xw)
        { "<leader>l", group = "LSP" },         -- LSP (lf)
        { "<leader>?", desc = "Search Keymaps" },
      })
    else
      -- Fallback for older which-key versions
      wk.register({
        x = { name = "Diagnostics" },
        l = { name = "LSP" },
        ["?"] = { name = "Search Keymaps" },
      }, { prefix = "<leader>" })
    end
  end,
}

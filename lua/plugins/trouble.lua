return {
  "folke/trouble.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    use_diagnostic_signs = true,
  },
  keys = {
    { "<leader>xx", function() require("trouble").toggle() end, desc = "Trouble: Toggle" },
    { "<leader>xd", function() require("trouble").toggle("document_diagnostics") end, desc = "Trouble: Document Diagnostics" },
    { "<leader>xw", function() require("trouble").toggle("workspace_diagnostics") end, desc = "Trouble: Workspace Diagnostics" },
  }
}

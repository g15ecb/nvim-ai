return {
  {
    "aznhe21/actions-preview.nvim",
    event = "LspAttach",
    dependencies = {
      "nvim-telescope/telescope.nvim",
    },
    opts = function()
      return {
        backend = { "telescope" },
        diff = {
          ctxlen = 3,
        },
        telescope = vim.tbl_deep_extend("force", require("telescope.themes").get_dropdown(), {
          sorting_strategy = "ascending",
          layout_strategy = "vertical",
          layout_config = {
            width = 0.8,
            height = 0.9,
            prompt_position = "top",
            preview_cutoff = 20,
            preview_height = function(_, _, max_lines)
              return math.max(max_lines - 15, 8)
            end,
          },
        }),
      }
    end,
  },
}

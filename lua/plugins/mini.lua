return {
  "echasnovski/mini.nvim",
  version = false,
  config = function()
    -- Setup sessions
    require("mini.sessions").setup()

    -- Delete buffers without disrupting window layout
    require("mini.bufremove").setup()

    -- Setup files explorer
    require("mini.files").setup()

    vim.api.nvim_create_autocmd("VimEnter", {
      group = vim.api.nvim_create_augroup("MiniFilesDir", { clear = true }),
      callback = function()
        local arg = vim.fn.argv(0)
        if vim.fn.argc() == 1 and arg ~= "" and vim.fn.isdirectory(arg) == 1 then
          require("mini.files").open(vim.fn.fnamemodify(arg, ":p"))
        end
      end,
    })

    -- Icon provider used by mini.files, snacks, lualine, etc.
    require("mini.icons").setup()
    require("mini.icons").mock_nvim_web_devicons()
  end,
}

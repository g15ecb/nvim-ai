return {
  "echasnovski/mini.nvim",
  version = false, -- last release is almost a year old, use latest commit
  config = function()
    require("mini.sessions").setup({
      -- The directory where sessions are saved.
      -- Defaults to `vim.fn.stdpath('data') .. '/mini-sessions/'`
      -- dir = vim.fn.stdpath('data') .. '/mini-sessions/',

      -- Whether to enable automatic session management
      -- (saving on exit, loading on entry).
      -- Defaults to `true`.
      -- autocmd = true,

      -- Hook function to run before saving a session.
      -- `function(session_path)`
      -- before_save = nil,

      -- Hook function to run after loading a session.
      -- `function(session_path)`
      -- after_load = nil,
    })
  end,
}
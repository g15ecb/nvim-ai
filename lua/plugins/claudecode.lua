return {
  "coder/claudecode.nvim",
  dependencies = { "folke/snacks.nvim" },
  -- Command stubs so :ClaudeCode* works before any <leader>a mapping loads the plugin.
  cmd = {
    "ClaudeCode",
    "ClaudeCodeFocus",
    "ClaudeCodeSelectModel",
    "ClaudeCodeAdd",
    "ClaudeCodeSend",
    "ClaudeCodeSendText",
    "ClaudeCodeTreeAdd",
    "ClaudeCodeStatus",
    "ClaudeCodeStart",
    "ClaudeCodeStop",
    "ClaudeCodeOpen",
    "ClaudeCodeClose",
    "ClaudeCodeDiffAccept",
    "ClaudeCodeDiffDeny",
    "ClaudeCodeCloseAllDiffs",
  },
  opts = {},
  config = function(_, opts)
    require("claudecode").setup(opts)

    -- The plugin maps nothing to leave terminal mode, and a single <Esc> goes to
    -- Claude. <C-j>/<C-k> are left alone here: Claude uses them for newline and
    -- kill-line, so <C-h> (unbound in Claude) is the way back to the editor.
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("ClaudeCodeTerminal", { clear = true }),
      pattern = "claudecode",
      callback = function(args)
        vim.keymap.set("t", "<C-q>", "<C-\\><C-n>", { buffer = args.buf, desc = "Claude: Leave terminal mode" })
        vim.keymap.set("t", "<C-h>", "<C-\\><C-n><C-w>h", { buffer = args.buf, desc = "Claude: Back to editor" })
      end,
    })
  end,
  keys = {
    { "<leader>a", nil, desc = "Claude Code" },

    -- Session
    { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Claude: Toggle" },
    { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Claude: Focus" },
    { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Claude: Resume session" },
    { "<leader>aC", "<cmd>ClaudeCode --continue<cr>", desc = "Claude: Continue last session" },
    { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>", desc = "Claude: Select model" },

    -- Context
    { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Claude: Add buffer" },
    { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Claude: Send selection" },
    {
      "<leader>as",
      "<cmd>ClaudeCodeTreeAdd<cr>",
      desc = "Claude: Add file",
      ft = { "minifiles", "snacks_picker_list" },
    },

    -- Diffs (lowercase acts on the current diff, uppercase on all, like <leader>hs/hS)
    { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude: Accept diff" },
    { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude: Deny diff" },
    { "<leader>aD", "<cmd>ClaudeCodeCloseAllDiffs<cr>", desc = "Claude: Close all diffs" },
  },
}

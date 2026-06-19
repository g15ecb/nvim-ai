return {
  "rachartier/tiny-code-action.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  event = "LspAttach",
  opts = {
    backend = "vim",
    picker = "snacks",
    resolve_timeout = 100,
    notify = {
      enabled = true,
      on_empty = true,
    },
    signs = {
      quickfix = { ">", { link = "DiagnosticWarning" } },
      refactor = { "R", { link = "DiagnosticInfo" } },
      ["refactor.extract"] = { "E", { link = "DiagnosticInfo" } },
      ["refactor.inline"] = { "I", { link = "DiagnosticInfo" } },
      ["source.organizeImports"] = { "O", { link = "DiagnosticWarning" } },
    },
  },
}

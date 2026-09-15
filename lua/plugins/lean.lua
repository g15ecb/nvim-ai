return {
  {
    "Julian/lean.nvim",
    ft = "lean",
    init = function()
      -- Default mappings live under <LocalLeader>, which is the same key as
      -- <leader> in this config, and would collide (e.g. <LocalLeader>w vs
      -- <leader>w "Save"). LSP mappings (gd/gl/gr/etc.) already work via the
      -- generic LspAttach autocmd in keymaps.lua, so only Lean-specific
      -- infoview/abbreviation commands are bound below.
      vim.g.lean_config = {
        lsp = { enable = true },
        mappings = false,
      }
    end,
    config = function()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "lean",
        group = vim.api.nvim_create_augroup("LeanKeymaps", { clear = true }),
        callback = function(args)
          local bufnr = args.buf
          local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
          end

          map("n", "<leader>li", "<Plug>(LeanInfoviewToggle)", "Lean: Toggle infoview")
          map("n", "<leader>lp", "<Plug>(LeanInfoviewPinTogglePause)", "Lean: Toggle pin pause")
          map("n", "<leader>lx", "<Plug>(LeanInfoviewAddPin)", "Lean: Add pin")
          map("n", "<leader>lc", "<Plug>(LeanInfoviewClearPins)", "Lean: Clear pins")
          map("n", "<leader>lr", "<Plug>(LeanRestartFile)", "Lean: Restart server")
          map("n", "<leader>l\\", "<Plug>(LeanAbbreviationsReverseLookup)", "Lean: Reverse-lookup unicode")
        end
      })
    end
  }
}

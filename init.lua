require("config.basic")
require("config.lazy")
require("config.keymaps")

-- Neovim 0.12 changed directive handler match format: captures are now
-- TSNode[] (a list) instead of TSNode. nvim-treesitter passes match[id]
-- directly to get_node_text without unwrapping, crashing in hover windows.
-- Wrap get_node_text to handle either form transparently.
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    local orig = vim.treesitter.get_node_text
    vim.treesitter.get_node_text = function(node, source, opts)
      if type(node) == "table" then
        node = node[1]
      end
      if not node then
        return ""
      end
      return orig(node, source, opts)
    end
  end,
})

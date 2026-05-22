-- Neovim 0.12 changed directive handler match format: captures are now
-- TSNode[] instead of TSNode. This wrapper keeps older Treesitter queries
-- from crashing when they pass match[id] directly to get_node_text.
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

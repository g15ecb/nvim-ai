return {
  'nvim-lualine/lualine.nvim',
  event = "VimEnter",
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  opts = function()
    local function lsp_status()
      local buf = vim.api.nvim_get_current_buf()
      local clients = {}
      if vim.lsp.get_clients then
        clients = vim.lsp.get_clients({ bufnr = buf })
      else
        clients = vim.lsp.get_active_clients({ bufnr = buf })
      end
      if #clients == 0 then return '' end
      local uniq = {}
      local order = {}
      for _, c in ipairs(clients) do
        if not uniq[c.name] then
          uniq[c.name] = true
          table.insert(order, c.name)
        end
      end
      return '  ' .. table.concat(order, ', ')
    end

    return {
      options = {
        theme = 'auto',
        globalstatus = true,
        section_separators = { left = '', right = '' },
        component_separators = { left = '|', right = '|' },
      },
      sections = {
        lualine_a = { 'mode' },
        lualine_b = {
          'branch',
          'diff',
          { 'diagnostics', sources = { 'nvim_diagnostic' }, symbols = { error = ' ', warn = ' ', info = ' ', hint = ' ' } },
        },
        lualine_c = { 'filename' },
        lualine_x = { lsp_status, 'encoding', 'fileformat', 'filetype' },
        lualine_y = { 'progress' },
        lualine_z = { 'location' },
      },
      inactive_sections = {
        lualine_a = {}, lualine_b = {}, lualine_c = { 'filename' }, lualine_x = { 'location' }, lualine_y = {}, lualine_z = {}
      },
    }
  end,
}

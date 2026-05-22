local M = {}

local function format_with_lsp(range, config)
  config = config or {}
  local bufnr = config.bufnr or vim.api.nvim_get_current_buf()
  local method = range and "textDocument/rangeFormatting" or "textDocument/formatting"
  local clients = vim.lsp.get_clients({ bufnr = bufnr, method = method })

  if #clients == 0 then
    if not config.silent then
      local scope = range and "selection" or "buffer"
      vim.notify(("No LSP client supports %s formatting"):format(scope), vim.log.levels.WARN)
    end
    return
  end

  local opts = { async = false, bufnr = bufnr }
  if range then
    opts.range = range
  end

  local ok, err = pcall(vim.lsp.buf.format, opts)
  if not ok then
    vim.notify("Formatting failed: " .. err, vim.log.levels.ERROR)
  end
end

function M.format(config)
  format_with_lsp(nil, config)
end

function M.format_range(config)
  local bufnr = vim.api.nvim_get_current_buf()
  local start_pos = vim.api.nvim_buf_get_mark(bufnr, "<")
  local end_pos = vim.api.nvim_buf_get_mark(bufnr, ">")
  local range = {
    start = { line = start_pos[1] - 1, character = start_pos[2] },
    ["end"] = { line = end_pos[1] - 1, character = end_pos[2] },
  }

  if
    range.start.line > range["end"].line
    or (range.start.line == range["end"].line and range.start.character > range["end"].character)
  then
    range.start, range["end"] = range["end"], range.start
  end

  vim.cmd("normal! <Esc>")
  format_with_lsp(range, config)
end

return M

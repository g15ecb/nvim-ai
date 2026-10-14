local M = {}

local function format(config)
  config = config or {}
  local bufnr = config.bufnr or vim.api.nvim_get_current_buf()
  local range = config.range
  local method = range and "textDocument/rangeFormatting" or "textDocument/formatting"

  if #vim.lsp.get_clients({ bufnr = bufnr, method = method }) == 0 then
    if not config.silent then
      local scope = range and "selection" or "buffer"
      vim.notify(("No LSP client supports %s formatting"):format(scope), vim.log.levels.WARN)
    end
    return
  end

  -- range is { start = {row, col}, ["end"] = {row, col} } in (1,0) indexing,
  -- the same shape nvim_buf_get_mark returns. vim.lsp.buf.format converts it.
  vim.lsp.buf.format({
    async = false,
    bufnr = bufnr,
    range = range,
  })
end

function M.format(config)
  format(config)
end

function M.format_range(config)
  config = vim.tbl_extend("force", {}, config or {})
  local bufnr = config.bufnr or vim.api.nvim_get_current_buf()
  local start_pos = vim.api.nvim_buf_get_mark(bufnr, "<")
  local end_pos = vim.api.nvim_buf_get_mark(bufnr, ">")
  if start_pos[1] > end_pos[1] or (start_pos[1] == end_pos[1] and start_pos[2] > end_pos[2]) then
    start_pos, end_pos = end_pos, start_pos
  end

  config.bufnr = bufnr
  config.range = {
    start = start_pos,
    ["end"] = end_pos,
  }
  format(config)
end

return M

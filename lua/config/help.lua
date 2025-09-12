local M = {}

local function center_size(cols_ratio, lines_ratio)
  local columns = vim.o.columns
  local lines = vim.o.lines - (vim.o.cmdheight or 0)
  local width = math.floor(columns * (cols_ratio or 0.8))
  local height = math.floor(lines * (lines_ratio or 0.7))
  local row = math.floor((lines - height) / 2 - 1)
  local col = math.floor((columns - width) / 2)
  return width, height, row, col
end

function M.open()
  local buf = vim.api.nvim_create_buf(false, true)
  local width, height, row, col = center_size(0.8, 0.7)

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = row,
    col = col,
    style = "minimal",
    border = "rounded",
  })

  local lines = {
    "Neovim Keymap Cheat Sheet",
    "",
    "Basics",
    "  <leader>w    Save",
    "  <leader>o    Close other windows",
    "  <leader>d    Delete buffer",
    "  <C-j>/<C-k>  Move between windows",
    "",
    "Search & Pickers",
    "  <leader>f    Find files (Telescope)",
    "  <leader>g    Live grep (Telescope)",
    "  <leader>b    Buffers (Telescope)",
    "  gl           Treesitter symbols (Telescope)",
    "  <leader>?    Search keymaps",
    "",
    "Diagnostics",
    "  <leader>xx   Trouble: toggle",
    "  <leader>xd   Trouble: document diagnostics",
    "  <leader>xw   Trouble: workspace diagnostics",
    "  [d / ]d      Prev/Next diagnostic",
    "  <leader>e    Line diagnostics",
    "",
    "LSP",
    "  gd           Peek definitions (Glance)",
    "  gr           Peek references (Glance)",
    "  gi           Peek implementations (Glance)",
    "  gy           Peek type definitions (Glance)",
    "  gD           Go to declaration",
    "  K            Hover",
    "  <leader>rn   Rename symbol",
    "  <leader>ca   Code action",
    "  <leader>lf   Format buffer",
  }

  vim.bo[buf].buftype = "nofile"
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].swapfile = false
  vim.bo[buf].modifiable = true
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.keymap.set({ "n", "v" }, "q", function()
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
  end, { buffer = buf, nowait = true, silent = true })
  vim.keymap.set({ "n", "v" }, "<Esc>", function()
    if vim.api.nvim_win_is_valid(win) then vim.api.nvim_win_close(win, true) end
  end, { buffer = buf, nowait = true, silent = true })
end

return M


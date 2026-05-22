local function get_lsp_clients(bufnr)
  if vim.lsp.get_clients then
    return vim.lsp.get_clients({ bufnr = bufnr })
  elseif vim.lsp.get_active_clients then
    return vim.lsp.get_active_clients({ bufnr = bufnr })
  end
  return {}
end

local function client_supports(client, method, capability)
  if client.supports_method then
    return client:supports_method(method)
  end
  if client.server_capabilities then
    return client.server_capabilities[capability]
  end
  return false
end

local function format_with_lsp(range, config)
  config = config or {}
  local bufnr = config.bufnr or vim.api.nvim_get_current_buf()
  local method = range and "textDocument/rangeFormatting" or "textDocument/formatting"
  local capability = range and "documentRangeFormattingProvider" or "documentFormattingProvider"
  local clients = get_lsp_clients(bufnr)
  local supported = {}

  for _, client in ipairs(clients) do
    if client_supports(client, method, capability) then
      table.insert(supported, client)
    end
  end

  if #supported == 0 then
    if not config.silent then
      local scope = range and "selection" or "buffer"
      vim.notify(
        ("No LSP client supports %s formatting"):format(scope),
        vim.log.levels.WARN,
        { title = "LSP Format" }
      )
    end
    return
  end

  local format_opts = { async = false, bufnr = bufnr }
  if range then
    format_opts.range = range
  end

  local hrtime = (vim.uv or vim.loop).hrtime
  local started = hrtime and hrtime() or nil
  local ok, err = pcall(vim.lsp.buf.format, format_opts)
  if not ok then
    vim.notify("Formatting failed: " .. err, vim.log.levels.ERROR, { title = "LSP Format" })
    return
  end

  if started and not config.silent then
    local elapsed = math.floor((hrtime() - started) / 1e6)
    vim.notify(
      ("Formatted with %s in %dms"):format(supported[1].name or "LSP", elapsed),
      vim.log.levels.INFO,
      { title = "LSP Format" }
    )
  end
end

local function code_action_with_preview()
  local ok, actions_preview = pcall(require, "actions-preview")
  if ok then
    actions_preview.code_actions()
    return
  end

  vim.lsp.buf.code_action()
end

-- noice hover doc scrolling
vim.keymap.set("n", "<C-f>", function()
  if not require("noice.lsp").scroll(4) then return "<C-f>" end
end, { silent = true, expr = true, desc = "Scroll hover doc down" })

vim.keymap.set("n", "<C-b>", function()
  if not require("noice.lsp").scroll(-4) then return "<C-b>" end
end, { silent = true, expr = true, desc = "Scroll hover doc up" })

-- basics
vim.keymap.set("n", "<leader>w", ":w<CR>", { desc = "Save" })
vim.keymap.set("n", "<leader>o", ":only<CR>", { desc = "Other window" })
vim.keymap.set("n", "<leader>d", ":bd<CR>", { desc = "Delete" })
vim.keymap.set("n", "<C-j>", ":wincmd j<CR>", { desc = "Move down" })
vim.keymap.set("n", "<C-k>", ":wincmd k<CR>", { desc = "Move up" })
vim.keymap.set("n", "q", "<Nop>", { desc = "Disable recording" })

-- telescope
vim.keymap.set("n", "<leader>e", function()
  require("mini.files").open(vim.api.nvim_buf_get_name(0), true)
end, { desc = "File Explorer" })

vim.keymap.set("n", "<leader>b", function()
  require("telescope.builtin").buffers()
end, { desc = "Show Buffers" })

-- Prefer git_files (fast), fallback to find_files
vim.keymap.set("n", "<leader>f", function()
  local builtin = require("telescope.builtin")
  local ok = pcall(builtin.git_files, { show_untracked = true })
  if not ok then
    builtin.find_files()
  end
end, { desc = "Project Files" })

vim.keymap.set("n", "<leader>g", function()
  require("telescope.builtin").live_grep()
end, { desc = "Live Grep" })

vim.keymap.set("n", "<leader>h", function()
  require("telescope.builtin").grep_string({
    search = vim.fn.expand("<cword>"),
  })
end)

vim.keymap.set({ "n", "v" }, "<leader>F", function()
  local mode = vim.fn.mode()
  local range

  if mode ~= "n" then
    local bufnr = vim.api.nvim_get_current_buf()
    local start_pos = vim.api.nvim_buf_get_mark(bufnr, "<")
    local end_pos = vim.api.nvim_buf_get_mark(bufnr, ">")

    range = {
      start = { line = start_pos[1], character = start_pos[2] },
      ["end"] = { line = end_pos[1], character = end_pos[2] },
    }

    if
        range.start.line > range["end"].line
        or (range.start.line == range["end"].line and range.start.character > range["end"].character)
    then
      range.start, range["end"] = range["end"], range.start
    end

    vim.cmd("normal! <Esc>")
  end

  format_with_lsp(range)
end, { desc = "Format buffer/selection (LSP)" })

vim.keymap.set("n", "gl", function()
  local builtin = require("telescope.builtin")
  local bufnr = vim.api.nvim_get_current_buf()
  local has_lsp = false

  if vim.lsp.get_clients then
    has_lsp = #vim.lsp.get_clients({ bufnr = bufnr }) > 0
  elseif vim.lsp.get_active_clients then
    has_lsp = #vim.lsp.get_active_clients({ bufnr = bufnr }) > 0
  end

  if has_lsp and builtin.lsp_document_symbols then
    builtin.lsp_document_symbols()
  else
    builtin.treesitter()
  end
end, { desc = "Document Symbols" })

vim.keymap.set("n", "gk", function()
  local builtin = require("telescope.builtin")
  local bufnr = vim.api.nvim_get_current_buf()
  local has_lsp = false

  if vim.lsp.get_clients then
    has_lsp = #vim.lsp.get_clients({ bufnr = bufnr }) > 0
  elseif vim.lsp.get_active_clients then
    has_lsp = #vim.lsp.get_active_clients({ bufnr = bufnr }) > 0
  end

  if has_lsp and builtin.lsp_dynamic_workspace_symbols then
    builtin.lsp_dynamic_workspace_symbols({
      symbols = { "class", "struct", "interface", "type", "enum" },
    })
  elseif builtin.treesitter then
    builtin.treesitter()
  else
    vim.notify("No LSP workspace symbols or Treesitter picker available", vim.log.levels.WARN)
  end
end, { desc = "Workspace Types" })

--vim.keymap.set("n", "gl", ":Treesitter ", { desc = "Disable recording" })

-- quick keymap search
vim.keymap.set("n", "<leader>?", function()
  require("telescope.builtin").keymaps()
end, { desc = "Search Keymaps" })

-- LSP buffer-local keymaps (single source of truth)
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("LspKeymaps", { clear = true }),
  callback = function(args)
    local bufnr = args.buf
    local function map(mode, lhs, rhs, desc, opts)
      local o = vim.tbl_extend("force", { buffer = bufnr, desc = desc }, opts or {})
      vim.keymap.set(mode, lhs, rhs, o)
    end

    -- Navigation (Glance where applicable)
    map("n", "gd", function()
      require("glance").open("definitions")
    end, "LSP: Peek Definitions", { nowait = true })
    map("n", "gr", function()
      require("glance").open("references")
    end, "LSP: Peek References", { nowait = true })
    map("n", "gi", function()
      require("glance").open("implementations")
    end, "LSP: Peek Implementations", { nowait = true })
    map("n", "gy", function()
      require("glance").open("type_definitions")
    end, "LSP: Peek Type Definitions", { nowait = true })
    map("n", "gh", function()
      require("telescope.builtin").lsp_incoming_calls()
    end, "LSP: Incoming Calls")
    map("n", "gD", vim.lsp.buf.declaration, "LSP: Goto Declaration", { nowait = true })

    -- Info/actions
    map("n", "H", vim.lsp.buf.hover, "LSP: Hover")
    map("n", "<leader>rn", vim.lsp.buf.rename, "LSP: Rename Symbol")
    map({ "n", "v" }, "<leader>ca", code_action_with_preview, "LSP: Code Action")

    -- Diagnostics
    map("n", "[d", function()
      vim.diagnostic.jump({ count = -1 })
    end, "LSP: Prev Diagnostic")
    map("n", "]d", function()
      vim.diagnostic.jump({ count = 1 })
    end, "LSP: Next Diagnostic")
    map("n", "<leader>xd", vim.diagnostic.open_float, "LSP: Line Diagnostics")

    -- Formatting
    map("n", "<leader>lf", function()
      format_with_lsp()
    end, "LSP: Format Buffer")
  end,
})

local format_on_save = vim.api.nvim_create_augroup("LspFormatOnSave", { clear = true })
vim.api.nvim_create_autocmd("BufWritePre", {
  group = format_on_save,
  pattern = { "*.rs", "*.lua", "*.py", "*.c", "*.cpp", "*.h", "*.ts" },
  callback = function(args)
    format_with_lsp(nil, { bufnr = args.buf, silent = true })
  end,
})

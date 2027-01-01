local M = {}
local pending

local function warn(message)
  vim.notify("CodeGraph: " .. message, vim.log.levels.WARN)
end

local function report(text)
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(text, "\n", { plain = true }))
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = "markdown"
  vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, desc = "Close CodeGraph report" })
  vim.api.nvim_open_win(buf, true, { split = "below" })
end

-- Unlike callers and impact, explore emits Markdown. Single-symbol answers
-- cite `file:line`, while broader queries group numbered source under **`file`**.
local function explore(text, add)
  local section
  for line in text:gmatch("[^\n]+") do
    local file = line:match("^%*%*`([^`]+)`%*%*")
    if file then
      section = file
    end
    local number, source = line:match("^(%d+)\t(.*)")
    if number then
      if section then
        add(section, tonumber(number), vim.trim(source))
        section = nil
      end
    else
      for path, row in line:gmatch("`([^`]+):(%d+)`") do
        add(path, tonumber(row))
      end
    end
  end
end

local function results(root, command, query, text)
  if command == "status" then
    return report(text)
  end
  local items, seen = {}, {}
  local function add(file, row, label)
    if type(file) ~= "string" or type(row) ~= "number" or row < 1 then
      return
    end
    local path = vim.uv.fs_realpath(root .. "/" .. file)
    if not path or not vim.startswith(path, root .. "/") or vim.fn.filereadable(path) ~= 1 then
      return
    end
    local key = path .. ":" .. row
    if not seen[key] then
      seen[key] = true
      table.insert(items, {
        text = file .. ":" .. row .. " " .. (label or ""),
        file = path,
        pos = { row, 0 },
        line = label,
      })
    end
  end

  local opts = { title = "CodeGraph " .. command .. ": " .. query, items = items, cwd = root, layout = "ivy" }
  if command == "explore" then
    explore(text, add)
    if #items == 0 then
      return report(text)
    end
    opts.title = opts.title .. "  [Ctrl-O: report]"
    opts.actions = {
      graph_report = function(picker)
        picker:close()
        vim.schedule(function()
          report(text)
        end)
      end,
    }
    opts.win = {
      input = { keys = { ["<c-o>"] = { "graph_report", mode = { "i", "n" } } } },
      list = { keys = { ["<c-o>"] = "graph_report" } },
    }
  else
    -- Missing symbols can produce a plain-text suggestion even with --json.
    local ok, data = pcall(vim.json.decode, text)
    local nodes = ok and type(data) == "table" and data[command == "callers" and "callers" or "affected"]
    if type(nodes) ~= "table" then
      return warn(text:sub(1, 300))
    end
    if data.changedOnDisk and #data.changedOnDisk > 0 then
      warn("Indexed files have changed. Run codegraph sync to refresh line numbers")
    end
    if data.ambiguous then
      opts.title = opts.title .. " (multiple definitions)"
    end
    if data.truncated then
      opts.title = opts.title .. " (truncated)"
    end
    for _, node in ipairs(nodes) do
      if node.lines and #node.lines > 0 then
        for _, row in ipairs(node.lines) do
          add(node.filePath, row, node.name)
        end
      else
        add(node.filePath, node.startLine, node.name)
      end
    end
    if #items == 0 then
      return warn("No " .. (command == "callers" and "callers" or "affected symbols") .. " for " .. query)
    end
  end
  Snacks.picker(opts)
end

local function run(root, command, query)
  if command ~= "status" and (not query or vim.trim(query) == "") then
    return
  end
  local argv = { "codegraph", command }
  if command == "callers" or command == "impact" then
    table.insert(argv, "--json")
  end
  if query then
    vim.list_extend(argv, { "--", query })
  end

  local buf = vim.api.nvim_get_current_buf()
  if pending then
    pending:kill(15)
  end
  local job
  job = vim.system(argv, { cwd = root, text = true, env = { NO_COLOR = "1" }, timeout = 30000 },
    vim.schedule_wrap(function(result)
      if pending ~= job then
        return
      end
      pending = nil
      if vim.api.nvim_get_current_buf() ~= buf then
        return
      end
      local out = vim.trim(result.stdout or "")
      local err = vim.trim(result.stderr or "")
      if result.code ~= 0 or out == "" then
        return warn(err ~= "" and err or out ~= "" and out or "No output from " .. command)
      end
      if err ~= "" then
        warn(err)
      end
      results(root, command, query, out)
    end))
  pending = job
end

function M.open(command)
  if vim.fn.executable("codegraph") ~= 1 then
    return warn("Install the codegraph CLI and ensure it is on PATH")
  end
  -- Stop at the worktree boundary even if an ancestor has its own index.
  local dir = vim.fs.root(0, { { ".codegraph", ".git" } })
  local root = dir and vim.uv.fs_realpath(dir)
  if not root or vim.fn.filereadable(root .. "/.codegraph/codegraph.db") ~= 1 then
    return warn("No index in this worktree. Run codegraph init --local-only at its root")
  end
  if command == "query" then
    vim.ui.input({ prompt = "CodeGraph query: " }, function(query)
      run(root, "explore", query)
    end)
  elseif command == "status" then
    run(root, command)
  else
    local symbol = vim.fn.expand("<cword>")
    if symbol == "" then
      return warn("Place the cursor on a symbol")
    end
    run(root, command, symbol)
  end
end

return M

-- Run in an isolated Neovim with just the locked picker and the real CLI.
local deps = assert(arg[1])
local config = vim.fn.getcwd()
vim.o.columns, vim.o.lines = 160, 48
vim.opt.rtp:prepend(config)
vim.opt.rtp:prepend(deps .. "/lazy.nvim")
require("config.basic")
local spec = require("plugins.snacks")
spec.dir = deps .. "/snacks.nvim"
vim.go.loadplugins = true -- -u NONE disables lazy.nvim setup by default.
require("lazy").setup({ spec }, {
  lockfile = deps .. "/lazy-lock.json",
  change_detection = { enabled = false },
  performance = { rtp = { reset = false } },
})
require("config.keymaps")
assert(Snacks and Snacks.picker, "Snacks failed to load")

local root = vim.fn.tempname() .. " graph project"
vim.fn.mkdir(root .. "/src", "p")
local file = root .. "/src/lib.rs"
vim.fn.writefile({
  "pub fn validate_term() -> bool { true }",
  "pub fn accept_entry() -> bool {",
  "    validate_term() &&",
  "    validate_term()",
  "}",
}, file)
local function run(...)
  local r = vim.system({ ... }, { cwd = root, text = true }):wait()
  assert(r.code == 0, r.stderr .. r.stdout)
end
run("git", "init", "-q")
run("git", "add", "src/lib.rs")
run("codegraph", "init", "--local-only", "--yes")
vim.cmd.edit(vim.fn.fnameescape(file))
local source = vim.api.nvim_get_current_buf()
local function invoke(key)
  vim.api.nvim_win_set_cursor(0, { 1, 9 })
  local map = vim.fn.maparg(";" .. key, "n", false, true)
  assert(map.callback, "Missing ;" .. key)
  map.callback()
end

local function picker(key)
  invoke(key)
  local p
  assert(vim.wait(10000, function()
    p = Snacks.picker.get()[1]
    return p and p:count() > 0 and p:current() ~= nil
  end), "No picker for ;" .. key)
  assert(p:current().file == file, vim.inspect(p:current()))
  print(";" .. key .. " " .. p:current().text)
  return p
end

local calls = picker("cc")
local rows = vim.tbl_map(function(item) return item.pos[1] end, calls:items())
table.sort(rows)
assert(vim.deep_equal(rows, { 3, 4 }), vim.inspect(rows))
local target = calls:current().pos[1]
assert(vim.wait(3000, function()
  local win = calls.preview.win.win
  if not win or not vim.api.nvim_win_is_valid(win) then return false end
  local preview = vim.api.nvim_win_get_buf(win)
  local line = vim.api.nvim_buf_get_lines(preview, target - 1, target, false)[1]
  return line and line:find("validate_term", 1, true) and vim.api.nvim_win_get_cursor(win)[1] == target
end), "Preview did not show the selected call site")
calls:action("confirm")
assert(vim.wait(2000, function()
  return vim.api.nvim_get_current_buf() == source and vim.fn.line(".") == target
end), "Call site jump failed")
local impact = picker("ci")
assert(vim.iter(impact:items()):any(function(item) return item.pos[1] == 2 end))
impact:close()
local explore = picker("ce")
explore:action("graph_report")
local function close_report()
  assert(vim.wait(5000, function() return vim.bo.filetype == "markdown" end), "No report")
  assert(vim.api.nvim_buf_line_count(0) > 1 and not vim.bo.modifiable)
  vim.cmd.close()
  assert(vim.api.nvim_get_current_buf() == source)
end
close_report()
vim.ui.input = function(_, done) done("validate_term accept_entry") end
picker("cq"):close()
invoke("cs")
close_report()

-- A nested repository without an index must never query the parent graph.
vim.fn.mkdir(root .. "/nested/.git", "p")
vim.cmd.edit(vim.fn.fnameescape(root .. "/nested/other.rs"))
local notice, notify = nil, vim.notify
vim.notify = function(msg) notice = msg end
invoke("cs")
assert(notice and notice:find("No index", 1, true), tostring(notice))
vim.notify = notify
vim.cmd("checkhealth snacks")
vim.api.nvim_buf_delete(source, { force = true })
vim.fn.delete(root, "rf")
print("CodeGraph navigation passed")

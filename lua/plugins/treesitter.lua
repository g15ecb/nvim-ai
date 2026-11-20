return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local treesitter = require("nvim-treesitter")
    treesitter.setup({
      install_dir = vim.fn.stdpath("data") .. "/site",
    })

    -- No-op once installed. Needs the tree-sitter CLI, not just the library.
    treesitter.install({ "lua", "rust", "java", "go", "gomod", "gosum", "gowork" })

    local group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true })
    local function start(bufnr)
      if not vim.api.nvim_buf_is_valid(bufnr) then
        return
      end
      -- get_parser returns nil (doesn't throw) when no grammar exists,
      -- e.g. Snacks' "snacks_layout_box" scratch buffers.
      local ok, parser = pcall(vim.treesitter.get_parser, bufnr)
      if not ok or not parser then
        return
      end
      vim.treesitter.start(bufnr)
      vim.bo[bufnr].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = group,
      callback = function(args)
        start(args.buf)
      end,
    })

    for _, bufnr in ipairs(vim.api.nvim_list_bufs()) do
      if vim.api.nvim_buf_is_loaded(bufnr) and vim.bo[bufnr].filetype ~= "" then
        start(bufnr)
      end
    end
  end,
}

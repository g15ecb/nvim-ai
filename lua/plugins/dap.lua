return {
  "mfussenegger/nvim-dap",
  dependencies = { "williamboman/mason.nvim" },
  config = function()
    local registry = require("mason-registry")
    registry.refresh(function()
      if registry.is_installed("codelldb") then
        return
      end
      local ok, pkg = pcall(registry.get_package, "codelldb")
      if not ok then
        vim.notify("codelldb is not in the Mason registry", vim.log.levels.WARN)
        return
      end
      vim.notify("Installing codelldb", vim.log.levels.INFO)
      pkg:install()
    end)

    local dap = require("dap")
    local widgets = require("dap.ui.widgets")
    local variables = widgets.sidebar(widgets.scopes)
    dap.listeners.after.event_initialized["variables"] = function(session)
      variables.open()
      session.on_close["debug_panes"] = vim.schedule_wrap(function()
        variables.close()
        for _, win in ipairs(vim.api.nvim_list_wins()) do
          if vim.api.nvim_win_get_buf(win) == session.term_buf then
            vim.api.nvim_win_close(win, true)
          end
        end
      end)
      vim.notify(
        "Debug: ;s continue | ;p breakpoint | ;j over | ;k into | ;L out | ;v variables | ;q stop",
        vim.log.levels.INFO
      )
    end

    dap.adapters.codelldb = {
      type = "server",
      port = "${port}",
      executable = {
        command = vim.fn.stdpath("data") .. "/mason/bin/codelldb",
        args = { "--port", "${port}" },
      },
    }
    dap.configurations.rust = {
      {
        name = "Rust executable",
        type = "codelldb",
        request = "launch",
        program = function()
          return vim.fn.input("Executable: ", vim.fn.getcwd() .. "/target/debug/", "file")
        end,
        cwd = "${workspaceFolder}",
        stopOnEntry = false,
      },
    }

    vim.keymap.set("n", "<leader>s", dap.continue, { desc = "Debug: Start / continue" })
    vim.keymap.set("n", "<leader>p", dap.toggle_breakpoint, { desc = "Debug: Toggle breakpoint" })
    vim.keymap.set("n", "<leader>j", dap.step_over, { desc = "Debug: Step over" })
    vim.keymap.set("n", "<leader>k", dap.step_into, { desc = "Debug: Step into" })
    -- Not <leader>l: that prefix is Lean and <leader>lf format.
    vim.keymap.set("n", "<leader>L", dap.step_out, { desc = "Debug: Step out" })
    vim.keymap.set("n", "<leader>v", variables.toggle, { desc = "Debug: Variables" })
    vim.keymap.set("n", "<leader>q", dap.terminate, { desc = "Debug: Stop" })
  end,
}

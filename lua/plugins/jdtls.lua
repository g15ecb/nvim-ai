return {
  "mfussenegger/nvim-jdtls",
  ft = { "java" },
  dependencies = { "neovim/nvim-lspconfig", "williamboman/mason.nvim", "hrsh7th/cmp-nvim-lsp" },
  config = function()
    local jdtls = require("jdtls")
    local util = require("lspconfig.util")
    local capabilities = require("cmp_nvim_lsp").default_capabilities()

    local root_markers = { ".git", "mvnw", "gradlew", "pom.xml", "build.gradle" }

    local function get_root_dir()
      return util.root_pattern(unpack(root_markers))(vim.fn.expand("%:p")) or util.root_pattern(unpack(root_markers))(vim.loop.cwd()) or vim.loop.cwd()
    end

    local function workspace_dir(root_dir)
      local project_name = vim.fn.fnamemodify(root_dir, ":p:h:t")
      return vim.fn.stdpath("data") .. "/jdtls/workspace/" .. project_name
    end

    local function jdtls_cmd(root_dir)
      local ok, mason_registry = pcall(require, "mason-registry")
      if not ok then return nil end
      local pkg = mason_registry.get_package("jdtls")
      local install_path = pkg:get_install_path()
      local launcher = vim.fn.glob(install_path .. "/plugins/org.eclipse.equinox.launcher_*.jar")
      local config_dir = install_path .. "/config_mac"
      if vim.fn.has("linux") == 1 then config_dir = install_path .. "/config_linux" end
      if vim.fn.has("win32") == 1 then config_dir = install_path .. "/config_win" end

      local vmargs = {
        "-Xms1g",
        "-Xmx8g",
        "-XX:+UseG1GC",
        "-XX:G1HeapRegionSize=16M",
        "-XX:+UseStringDeduplication",
        "-Dlog.protocol=true",
        "-Dlog.level=ERROR",
        "--add-modules=ALL-SYSTEM",
        "--add-opens", "java.base/java.util=ALL-UNNAMED",
        "--add-opens", "java.base/java.lang=ALL-UNNAMED",
      }

      local cmd = { "java" }
      vim.list_extend(cmd, vmargs)
      vim.list_extend(cmd, { "-jar", launcher, "-configuration", config_dir, "-data", workspace_dir(root_dir) })
      return cmd
    end

    local function on_attach(client, bufnr)
      -- Reuse global LSP keymaps; add Java-specific helpers
      jdtls.setup_dap({ hotcodereplace = "auto" })
      jdtls.setup.add_commands()
      local map = function(mode, lhs, rhs, desc)
        vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
      end
      -- Keep LSP keymaps consistent with other servers
      map("n", "H", vim.lsp.buf.hover, "LSP: Hover")
      map("n", "<leader>lo", jdtls.organize_imports, "Java: Organize Imports")
      map("n", "<leader>lt", jdtls.test_class, "Java: Test Class")
      map("n", "<leader>ln", jdtls.test_nearest_method, "Java: Test Nearest")
      map("n", "<leader>le", jdtls.extract_variable, "Java: Extract Variable")
      map("v", "<leader>le", function() jdtls.extract_variable(true) end, "Java: Extract Variable")
      map("v", "<leader>lm", function() jdtls.extract_method(true) end, "Java: Extract Method")
    end

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "java",
      group = vim.api.nvim_create_augroup("JDTLS_START", { clear = true }),
      callback = function()
        local root = get_root_dir()
        local cmd = jdtls_cmd(root)
        if not cmd then return end
        local config = {
          cmd = cmd,
          root_dir = root,
          capabilities = capabilities,
          on_attach = on_attach,
          settings = {
            java = {
              signatureHelp = { enabled = true },
              completion = { maxResults = 100 },
              referencesCodeLens = { enabled = false },
              configuration = { updateBuildConfiguration = "interactive" },
            },
          },
          init_options = { bundles = {} },
        }
        require("jdtls").start_or_attach(config)
      end,
    })
  end,
}

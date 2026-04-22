return {
  {
    "mfussenegger/nvim-jdtls",
    ft = "java",
    dependencies = {
      "williamboman/mason.nvim",
      "neovim/nvim-lspconfig",
    },
    config = function()
      local registry = require("mason-registry")
      local pkg = registry.get_package("jdtls")
      local install_path = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", "jdtls")

      local function java_root(bufname)
        local root = vim.fs.root(bufname, {
          "gradlew",
          "mvnw",
          "pom.xml",
          "build.gradle",
          "build.gradle.kts",
          ".git",
        })
        return root and vim.fs.normalize(root) or nil
      end

      local function workspace_dir(root_dir)
        local project = vim.fs.basename(root_dir)
        local hash = vim.fn.sha256(root_dir):sub(1, 12)
        local dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", project .. "-" .. hash)
        vim.fn.mkdir(dir, "p")
        return dir
      end

      local uname = vim.loop.os_uname()
      local system = uname.sysname
      local machine = uname.machine
      local config_dir
      if vim.fn.has("win32") == 1 then
        config_dir = "config_win"
      elseif system == "Darwin" then
        config_dir = machine == "arm64" and "config_mac_arm" or "config_mac"
      else
        config_dir = machine == "aarch64" and "config_linux_arm" or "config_linux"
      end

      local function start_jdtls(bufnr)
        local bufname = vim.api.nvim_buf_get_name(bufnr)
        if bufname == "" then
          return
        end

        local root_dir = java_root(bufname)
        if not root_dir then
          return
        end

        if not pkg:is_installed() then
          pkg:install()
          vim.notify("Installing jdtls via Mason. Reopen the Java buffer once installation finishes.", vim.log.levels.INFO)
          return
        end

        local capabilities = require("blink.cmp").get_lsp_capabilities()
        local jdtls = require("jdtls")
        local extended = jdtls.extendedClientCapabilities
        extended.resolveAdditionalTextEditsSupport = true

        jdtls.start_or_attach({
          name = "jdtls",
          cmd = {
            vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin", "jdtls"),
            "-configuration",
            vim.fs.joinpath(install_path, config_dir),
            "-data",
            workspace_dir(root_dir),
          },
          root_dir = root_dir,
          capabilities = capabilities,
          init_options = {
            bundles = {},
            extendedClientCapabilities = extended,
          },
          settings = {
            java = {
              format = {
                enabled = false,
              },
            },
          },
        })
      end

      local group = vim.api.nvim_create_augroup("JavaJdtlsSetup", { clear = true })
      vim.api.nvim_create_autocmd("FileType", {
        pattern = "java",
        group = group,
        callback = function(args)
          start_jdtls(args.buf)
        end,
      })

      if vim.bo.filetype == "java" then
        start_jdtls(vim.api.nvim_get_current_buf())
      end
    end,
  },
}

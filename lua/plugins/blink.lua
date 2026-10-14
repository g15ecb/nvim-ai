return {
  "saghen/blink.cmp",
  version = "*", -- pulls latest release tag (required for pre-built Rust binary)
  dependencies = { "folke/lazydev.nvim" },
  opts = {
    keymap = { preset = "super-tab" },
    -- super-tab preset behaviour:
    --   Tab     → accept ghost text if visible, else select next menu item
    --   S-Tab   → select previous menu item
    --   CR      → accept selected item
    --   C-e     → dismiss
    --   C-Space → force open menu

    appearance = {
      nerd_font_variant = "mono", -- matches JetBrains Mono Nerd Font
    },

    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
      per_filetype = {
        lua = { inherit_defaults = true, "lazydev" },
      },
      providers = {
        lazydev = {
          name = "LazyDev",
          module = "lazydev.integrations.blink",
          score_offset = 100,
        },
      },
    },

    completion = {
      ghost_text = { enabled = true },
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 200,
      },
    },

    signature = { enabled = true },
  },
}

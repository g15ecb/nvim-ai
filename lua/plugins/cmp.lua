return {
  {
    'saghen/blink.cmp',
    version = '*', -- pulls latest release tag (required for pre-built Rust binary)
    opts = {
      keymap = { preset = 'super-tab' },
      -- super-tab preset behaviour:
      --   Tab     → accept ghost text if visible, else select next menu item
      --   S-Tab   → select previous menu item
      --   CR      → accept selected item
      --   C-e     → dismiss
      --   C-Space → force open menu

      appearance = {
        nerd_font_variant = 'mono', -- matches JetBrains Mono Nerd Font
      },

      sources = {
        default = { 'lsp', 'buffer' },
      },

      completion = {
        ghost_text = { enabled = true },
        documentation = {
          auto_show = true,
          auto_show_delay_ms = 200,
        },
        menu = {
          border = 'rounded',
        },
      },

      signature = { enabled = true }, -- signature help popup on function args
    },
  },
}

# Neovim Configuration

This project is a modular Lua Neovim configuration using `lazy.nvim`.

## Project Overview

- **Plugin manager:** `lazy.nvim`, configured in `lua/config/lazy.lua`.
- **Entry point:** `init.lua`, which loads basic settings, lazy.nvim, keymaps, and compatibility shims.
- **Core config:**
  - `lua/config/basic.lua`: editor options and load-order-sensitive globals.
  - `lua/config/keymaps.lua`: global keymaps and LSP buffer-local mappings.
  - `lua/config/treesitter_compat.lua`: Neovim 0.12 Treesitter compatibility shim.

## Key Plugins

- **LSP/tooling:** `nvim-lspconfig`, `mason.nvim`, `mason-lspconfig.nvim`
- **Configured LSPs:** `lua_ls`, `ruff`, `rust_analyzer`, `clangd`, `ts_ls`
- **Completion:** `blink.cmp`
- **Search/navigation:** `telescope.nvim` with `telescope-fzf-native.nvim`
- **Syntax:** `nvim-treesitter`
- **UI:** `gruvbox.nvim`, `lualine.nvim`, `gitsigns.nvim`, `mini.nvim`

LSP navigation and diagnostics use Telescope pickers. Formatting is handled only by attached LSP clients through `vim.lsp.buf.format`.

## Running

There is no build step. Start Neovim with `nvim`. Manage plugins with `:Lazy`, `:Lazy update`, and `:Lazy sync`.

## Development Conventions

- Add plugins as new files in `lua/plugins/`.
- Add LSP servers in `lua/plugins/lsp.lua`, in both `ensure_installed` and the `servers` table.
- Add Treesitter parsers in `lua/plugins/treesitter.lua`.
- Keep LSP-specific keymaps in the `LspAttach` autocommand in `lua/config/keymaps.lua`.

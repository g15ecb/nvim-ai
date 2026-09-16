# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a personal Neovim configuration written in Lua, using `lazy.nvim` as the plugin manager. There is no application code to build — the "product" is the editor config itself.

## Commands

There is no build step. Validate changes by exercising Neovim directly:

- `nvim` — boots the config; lazy.nvim bootstraps itself on first run.
- `nvim "+Lazy"` — open the plugin manager UI.
- `nvim "+Lazy sync" +qa` — install/clean/update plugins to match `lazy-lock.json`.
- `nvim --headless "+checkhealth" +qa` — run health checks for tooling/provider issues.

No automated test suite exists. After editing, start `nvim`, confirm the touched area loads without error, and run `:checkhealth` for the relevant subsystem. For LSP/plugin changes, also run `:Lazy sync` and manually exercise the affected keymap/workflow.

Dependencies to be aware of:
- `telescope-fzf-native.nvim` requires `make` to build its native extension.
- Rust test support expects `cargo-nextest`.
- Icons require a Nerd Font-patched font (JetBrains Mono Nerd Font is the one this config assumes).

## Architecture

**Load order** (from `init.lua`, order matters):
1. `lua/config/basic.lua` — leader key (`;`), core `vim.opt` settings, autoread/checktime autocmd. Must load first since it sets `mapleader`/`maplocalleader` before anything binds keys.
2. `lua/config/lazy.lua` — bootstraps lazy.nvim (clones it if missing) and loads every spec under `lua/plugins/*.lua` via `{ import = "plugins" }`.
3. `lua/config/keymaps.lua` — all non-plugin-local keymaps, including the `LspAttach` autocmd that wires up LSP-specific keymaps and a `BufWritePre` autocmd that runs format-on-save for `*.rs` and `*.lua`.
4. `lua/config/treesitter_compat.lua` — a compatibility shim patching `vim.treesitter.get_node_text` for a Neovim 0.12 API change (older TS queries pass captures as `TSNode[]` now instead of a bare `TSNode`).

**Plugin specs** (`lua/plugins/*.lua`): one file per plugin or tightly-related group, each returning a `lazy.nvim` spec table. Notable ones:
- `lsp.lua` — the LSP core. Configures `mason-lspconfig` (ensures `rust_analyzer` and `lua_ls`), builds capabilities from `blink.cmp`, then loops over a `servers` table calling `vim.lsp.config()` + `vim.lsp.enable()` per server (the new Neovim 0.11+ native LSP config API, not `lspconfig.setup()`). Also installs an `LspAttach` autocmd that deduplicates same-name clients per buffer/root (prevents doubled diagnostics), and configures `vim.diagnostic.config()` for signs/float/virtual text. Guards against double-setup with `vim.g.__lsp_setup_done`.
- `mason.lua` — just the Mason UI/log config; installation lists live in `lsp.lua`, not here.
- `cmp.lua` — `blink.cmp` (Rust-backed completion engine, not nvim-cmp) with `super-tab` keymap preset; supplies `capabilities` consumed by `lsp.lua`.
- `treesitter.lua` — `ensure_installed` parser list and highlight/indent config.
- `telescope.lua` — heavily customized: skips previews for files >100KB, prefers `rg`/`fd` with a shared set of ignore globs (`node_modules`, `dist`, `build`, `target`, `vendor`), loads the `fzf` native extension if available.
- `mini.lua` — `mini.nvim` submodules used: `mini.sessions`, `mini.bufremove`, `mini.files` (file explorer, bound to `<leader>e`).
- `snacks.lua` — used specifically as the picker backend for `tiny-code-action.lua` (`picker = "snacks"`).
- `gruvbox.lua` — colorscheme, with a custom background override (`#191919`) applied after `setup()`.
- `lsp_format.lua` (in `config/`, not `plugins/`) — shared formatting helper (`M.format`, `M.format_range`) used by both the manual `<leader>F` keymap and the format-on-save autocmd; checks for LSP clients supporting the formatting method before calling `vim.lsp.buf.format`.

**Formatting model**: there is no dedicated formatter plugin (no conform.nvim, etc.) — all formatting goes through attached LSP clients via `lsp_format.lua`.

**Language server baseline**: Rust, Lua, and Quint. Mason ensures `rust_analyzer` and `lua_ls` are installed; automatic server enabling is disabled, and `lsp.lua` explicitly enables these three servers. Quint uses the separately installed `quint-language-server` executable, with filetype detection and Vim syntax highlighting in `ftdetect/quint.lua` and `syntax/quint.vim`.

**Keymap convention**: leader is `;`. Global keymaps live in `lua/config/keymaps.lua`; LSP-specific keymaps are scoped to the buffer inside the `LspAttach` autocmd there rather than being set globally. Plugin-specific keymaps (e.g. `flash.nvim`) are declared inline in that plugin's spec via the `keys` table instead.

## Coding Style

- Lua, 2-space indentation, `snake_case` locals.
- One plugin (or a closely related small group) per file in `lua/plugins/`, each returning a lazy.nvim spec table.
- Comments only where load order, compatibility shims, or non-obvious plugin behavior warrants explanation (see `treesitter_compat.lua` for the pattern).
- Version pins are managed via `lazy-lock.json` — don't hand-edit it; let `:Lazy` commands update it.

## Commit Conventions

Recent history mixes short imperative subjects (`hover doc keybinding`) with occasional Conventional Commit prefixes (`feat: replace nvim-cmp with blink.cmp`, `fix: remove gopls from LSP config`). Keep one logical change per commit.

# CLAUDE.md

This file provides guidance to Claude Code when working with this repository.

## Overview

This is a Lua-based Neovim configuration using `lazy.nvim` for plugin management. There is no build process; launching `nvim` is sufficient, and lazy.nvim auto-installs plugins on first run.

## Plugin Management

- **`:Lazy`** — open lazy.nvim UI
- **`:Lazy update`** — update all plugins
- **`:Lazy sync`** — install, clean, and update to match the lock file
- Lock file: `lazy-lock.json` pins plugin versions

## Architecture

```
init.lua                    # Loads basic -> lazy -> keymaps -> compatibility shims
lua/config/
  basic.lua                 # Editor settings loaded before plugins
  lazy.lua                  # lazy.nvim bootstrap and plugin import
  keymaps.lua               # Global and LspAttach keymaps
  treesitter_compat.lua     # Neovim 0.12 compatibility shim
lua/plugins/                # One plugin or related plugin group per file
```

`basic.lua` sets `mapleader = ";"` before lazy.nvim loads. LSP keymaps are defined in an `LspAttach` autocommand in `keymaps.lua`.

## Key Files

| File | Purpose |
|------|---------|
| `lua/plugins/lsp.lua` | LSP server setup, Mason LSP install list, diagnostics UI, client dedupe |
| `lua/plugins/mason.lua` | Mason UI settings |
| `lua/plugins/cmp.lua` | Completion with blink.cmp |
| `lua/plugins/telescope.lua` | Fuzzy finder with fzf-native |
| `lua/plugins/treesitter.lua` | Syntax parsers |

## LSP Servers

Configured in `lua/plugins/lsp.lua`:

- `lua_ls` — Lua, with lazydev.nvim for Neovim API hints
- `rust_analyzer` — Rust
- `ruff` — Python
- `ts_ls` — TypeScript/JavaScript
- `clangd` — C/C++

To add a new LSP, add the server name to both `ensure_installed` and the `servers` table in `lua/plugins/lsp.lua`.

## Formatting

Formatting is LSP-only via `vim.lsp.buf.format`. Format-on-save runs for `*.rs`, `*.lua`, `*.py`, `*.c`, `*.cpp`, `*.h`, and `*.ts`.

## Prerequisites

- Neovim 0.12+
- JetBrains Mono Nerd Font or another Nerd Font
- `fd` and `rg` for Telescope file and grep operations
- `cargo-nextest` for Rust tests

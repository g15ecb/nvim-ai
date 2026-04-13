# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a Neovim configuration written in Lua using `lazy.nvim` for plugin management. There is no build process — launching `nvim` is sufficient; lazy.nvim auto-installs plugins on first run.

## Plugin Management

- **`:Lazy`** — open lazy.nvim UI
- **`:Lazy update`** — update all plugins
- **`:Lazy sync`** — install/clean/update to match lock file
- Lock file: `lazy-lock.json` pins all plugin versions

## Architecture

```
init.lua                    # Loads basic → lazy → keymaps (in that order)
lua/config/
  basic.lua                 # Editor settings (runs before plugins)
  keymaps.lua               # All keymaps: global + LspAttach autocommand
  lazy.lua                  # lazy.nvim bootstrap + plugin dir setup
lua/plugins/                # One file per plugin (18 files)
```

**Load order matters:** `basic.lua` sets `mapleader = ";"` before lazy.nvim loads, so it must run first.

**LSP keymaps** are defined inside an `LspAttach` autocommand in `keymaps.lua` — this is the single source of truth for all LSP bindings.

## Key Configuration Files

| File | Purpose |
|------|---------|
| `lua/plugins/lsp.lua` | LSP server setup, diagnostics UI, client dedup |
| `lua/plugins/mason.lua` | Tool installer (LSP servers, formatters) |
| `lua/plugins/cmp.lua` | Completion (nvim-cmp + vim-vsnip + lspkind) |
| `lua/plugins/conform.lua` | Formatting (google-java-format for Java) |
| `lua/plugins/telescope.nvim.lua` | Fuzzy finder with fzf-native |
| `lua/plugins/treesitter.nvim.lua` | Syntax parsers |

## LSP Servers

Configured in `lua/plugins/lsp.lua`:
- `lua_ls` — Lua (with lazydev.nvim for Neovim API hints)
- `rust_analyzer` — Rust
- `ruff` — Python
- `ts_ls` — TypeScript/JavaScript
- `clangd` — C/C++
- `jdtls` — Java

To add a new LSP: add server name to `ensure_installed` in `lua/plugins/mason.lua`, add config entry to `servers` table in `lua/plugins/lsp.lua`.

## Format-on-Save Behavior

- **LSP-based:** Triggers on save for `*.rs`, `*.lua`, `*.py`, `*.c`, `*.cpp`, `*.h`, `*.ts`
- **conform.nvim (Java):** Only activates if `.nvim-format-on-save` marker file exists at git root

## Adding a New Plugin

Create `lua/plugins/<name>.lua` returning a lazy.nvim spec table, then restart Neovim.

## Adding a Treesitter Parser

Add the language name to `ensure_installed` in `lua/plugins/treesitter.nvim.lua`.

## Prerequisites

- Neovim 0.11+ (config uses native LSP APIs with 0.10 fallback)
- JetBrains Mono Nerd Font (for icons)
- `fd` and `rg` (ripgrep) for Telescope file/grep operations
- `cargo-nextest` for Rust tests
- `google-java-format` (installed via Mason) for Java formatting

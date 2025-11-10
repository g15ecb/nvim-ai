# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

This is a personal Neovim configuration written in Lua using lazy.nvim for plugin management. The configuration emphasizes LSP integration, fast fuzzy finding, and a minimal but powerful setup focused on productivity.

## Development Commands

### Plugin Management
- **Install/update plugins**: Launch `nvim` (lazy.nvim auto-installs on first run)
- **Update all plugins**: `:Lazy update` (inside Neovim)
- **Check plugin status**: `:Lazy` or `:Lazy check`
- **Sync plugins headlessly**: `nvim --headless "+Lazy sync" +qa`
- **Check health**: `nvim --headless "+checkhealth" +qa`

### Testing Changes
- **Test with clean config**: `nvim --clean -u init.lua` (isolates this config from system plugins)
- **View messages/errors**: `:messages` (inside Neovim)

### External Tool Requirements
- **Font**: Requires a Nerd Font (e.g., JetBrains Mono Nerd Font)
- **Rust testing**: Requires `cargo-nextest` installed
- **GitHub Copilot auth**: Clear `~/.config/github-copilot/` if authentication breaks

## Architecture

### Configuration Flow
1. `init.lua` - Entry point, loads three core modules in order:
   - `config.basic` - Fundamental editor settings (leader key, indentation, colors)
   - `config.lazy` - Bootstraps lazy.nvim plugin manager
   - `config.keymaps` - Global and LSP keybindings

2. Plugin loading:
   - lazy.nvim automatically imports all files from `lua/plugins/`
   - Each plugin gets its own file (e.g., `lsp.lua`, `telescope.lua`)
   - `lazy-lock.json` pins versions (only update via `:Lazy` commands)

### Leader Key
- Leader is set to `;` (semicolon) in `lua/config/basic.lua:11`
- All custom keymaps use leader prefix (e.g., `;f` for file search, `;w` for save)

### LSP Architecture
The LSP setup (`lua/plugins/lsp.lua`) has several important characteristics:

- **Automatic installation**: Mason ensures LSP servers are installed automatically
- **Current LSP servers**: lua_ls, pyrefly (not pyright), rust_analyzer, clangd, jdtls
- **Modern compatibility**: Detects Neovim 0.11+ and uses native `vim.lsp.config`/`vim.lsp.enable` when available
- **Deduplication**: Automatically prevents multiple instances of the same LSP server attaching to the same buffer (lsp.lua:68-95)
- **Keybindings**: All LSP keymaps are set via `LspAttach` autocmd in `lua/config/keymaps.lua:174-216`
- **Format on save**: Enabled for `.rs`, `.lua`, `.py`, `.c`, `.cpp`, `.h` files (keymaps.lua:218-225)

### Custom Format Logic
The configuration includes a custom LSP formatting function (`lua/config/keymaps.lua:20-67`) that:
- Works with both range (visual selection) and buffer formatting
- Handles Neovim API compatibility (supports both old and new APIs)
- Shows timing notifications for formatting operations
- Gracefully handles missing formatter support

### Key Plugins and Their Roles

- **Telescope** (`lua/plugins/telescope.lua`):
  - Uses "ivy" theme for compact interface
  - Optimized with fzf-native for speed
  - Skips preview for files >100KB to avoid lag
  - Prefers `fd` for file search if available, otherwise falls back to default
  - Git-aware: `<leader>f` tries git_files first, falls back to find_files

- **Mini.nvim** (`lua/plugins/mini.lua`):
  - mini.files: File explorer (opened with `<leader>e`)
  - mini.sessions: Session management

- **Glance** (`lua/plugins/glance.lua`):
  - Provides peek windows for LSP navigation
  - Used for gd (definitions), gr (references), gi (implementations), gy (type definitions)

- **Treesitter** (`lua/plugins/treesitter.lua`):
  - Handles syntax highlighting and code understanding
  - Fallback for symbol navigation when LSP unavailable

### Important Keymaps

Core navigation (defined in `lua/config/keymaps.lua`):
- `;f` - Find files (git-aware)
- `;g` - Live grep
- `;b` - Buffer list
- `;e` - File explorer (mini.files)
- `;w` - Save
- `;d` - Delete buffer
- `;F` - Format buffer/selection (LSP)
- `;?` - Search all keymaps

LSP keymaps (buffer-local, active when LSP attached):
- `gd` - Peek definitions
- `gr` - Peek references
- `gi` - Peek implementations
- `gy` - Peek type definitions
- `gD` - Go to declaration
- `H` - Hover documentation
- `;rn` - Rename symbol
- `;ca` - Code action
- `[d`/`]d` - Previous/next diagnostic
- `;xd` - Show line diagnostics
- `gl` - Document symbols (LSP or Treesitter fallback)
- `gk` - Workspace type symbols

## Code Style

- **Indentation**: 2 spaces (tabs=2, shiftwidth=2, expandtab=true)
- **Java override**: Java files also use 2 spaces (not 4)
- **Strings**: Prefer double quotes
- **Plugin specs**: Each plugin file should `return { ... }` a table
- **Keymap descriptions**: Always include `{ desc = "..." }` for discoverability

## Making Changes

### Adding a New Plugin
1. Create `lua/plugins/new-plugin.lua`
2. Return a lazy.nvim spec table with the plugin URL
3. Optionally add `config`, `dependencies`, `version`, etc.
4. Restart Neovim (lazy.nvim auto-installs)

### Adding an LSP Server
1. Edit `lua/plugins/lsp.lua`
2. Add server name to `ensure_installed` table (line 17-24)
3. Optionally add custom settings in `servers` table (line 38-52)
4. Restart Neovim or run `:Mason` to verify installation

### Adding Treesitter Parser
1. Edit `lua/plugins/treesitter.lua`
2. Add language to `ensure_installed` list
3. Restart Neovim or run `:TSUpdate`

### Modifying Keymaps
- **Global keymaps**: Edit `lua/config/keymaps.lua` (lines 69-171)
- **LSP keymaps**: Edit the `LspAttach` autocmd callback (lines 174-216)
- Always include descriptive `desc` parameter for Telescope keymap search

## Troubleshooting

- **LSP not attaching**: Run `:LspInfo` to check status, verify server in `:Mason`
- **Formatting not working**: Check `<leader>F` keybind, verify LSP supports formatting with `:LspInfo`
- **Copilot issues**: Delete `~/.config/github-copilot/` and re-authenticate
- **Missing icons**: Install a Nerd Font patched version of your preferred font
- **Plugin issues**: Run `:checkhealth` to diagnose, check `:Lazy` for errors

## Commit Style

Based on git history, commits use:
- Lowercase, imperative mood ("add feature", "fix bug", not "Added feature")
- Concise one-line summaries
- Examples: "mini explorer", "mini sessions", "gemini changes"

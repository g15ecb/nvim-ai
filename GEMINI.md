# Neovim Configuration

This project is a Neovim configuration written in Lua. It uses `lazy.nvim` for plugin management and is structured to be modular and easy to maintain.

## Project Overview

The configuration is centered around modern Neovim features, with a strong emphasis on LSP (Language Server Protocol) integration, autocompletion, and efficient navigation.

- **Plugin Manager:** [lazy.nvim](https://github.com/folke/lazy.nvim) is used for declaratively managing plugins. The configuration is located in `lua/config/lazy.lua`, and it loads plugin specifications from the `lua/plugins/` directory.
- **Entry Point:** `init.lua` is the main entry point, responsible for loading basic settings, keymaps, and bootstrapping the plugin manager.
- **Core Configuration:**
    - `lua/config/basic.lua`: Contains fundamental editor settings (e.g., indentation, line numbers, colors).
    - `lua/config/keymaps.lua`: Defines global and plugin-specific keybindings, including extensive LSP mappings.
- **Key Plugins:**
    - **LSP & Tooling:**
        - `neovim/nvim-lspconfig` and `williamboman/mason.nvim`: For managing and configuring LSP servers.
        - **Installed LSPs:** `lua_ls`, `pyrefly`, `rust_analyzer`, `clangd`, `jdtls`.
    - **Completion:**
        - `hrsh7th/nvim-cmp`: Provides autocompletion, sourced from the LSP and buffer contents.
    - **Fuzzy Finding & UI:**
        - `nvim-telescope/telescope.nvim`: Used for finding files, searching text (`live_grep`), and navigating buffers. It is optimized with `telescope-fzf-native.nvim`.
        - `nvim-treesitter/nvim-treesitter`: For robust syntax highlighting and indentation.
    - **User Experience:**
        - `gruvbox.nvim`: The primary colorscheme.
        - `lualine.nvim`: A feature-rich status line.
        - `glance.nvim`: Provides a modal window for LSP actions like "peek definition" and "peek references".
        - `trouble.nvim`: A pretty list for diagnostics.

## Building and Running

There is no traditional "build" process for this project.

1.  **Installation:**
    - Clone this repository into `~/.config/nvim`.
    - Launch Neovim (`nvim`). `lazy.nvim` will automatically bootstrap itself and install all the plugins specified in the configuration and locked in `lazy-lock.json`.

2.  **Running:**
    - Simply start Neovim by running `nvim` in your terminal.

3.  **Managing Plugins:**
    - **Update:** Run `:Lazy update` inside Neovim to update all plugins to their latest versions.
    - **View Status:** Run `:Lazy` to open the `lazy.nvim` interface to view the status of your plugins.

## Development Conventions

The configuration is designed to be easily extensible.

-   **Adding a New Plugin:**
    1.  Find the plugin on GitHub.
    2.  Create a new file in the `lua/plugins/` directory (e.g., `lua/plugins/new-plugin.lua`).
    3.  Add the plugin's specification to the file. For example:
        ```lua
        return {
          "author/new-plugin.nvim",
          -- Optional: specify a version or branch
          version = "1.0.0",
          -- Optional: add dependencies
          dependencies = { "nvim-lua/plenary.nvim" },
          -- Optional: configure the plugin
          config = function()
            require("new-plugin").setup({
              -- configuration options
            })
          end,
        }
        ```
    4.  Restart Neovim. `lazy.nvim` will automatically install the new plugin.

-   **Modifying Keymaps:**
    - Edit `lua/config/keymaps.lua` to change or add keybindings. LSP-specific keymaps are defined within an `LspAttach` autocommand to ensure they are only active in buffers with an active LSP client.

-   **Adding a New Language Server (LSP):**
    1.  Open `lua/plugins/lsp.lua`.
    2.  Add the desired LSP server name from `mason.nvim` to the `ensure_installed` table within the `mason-lspconfig` setup.
    3.  If the server requires custom settings, add a new entry to the `servers` table in the same file.

-   **Adding Treesitter Parser:**
    1.  Open `lua/plugins/treesitter.lua`.
    2.  Add the language parser name to the `ensure_installed` table.

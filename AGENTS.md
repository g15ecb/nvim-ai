# Repository Guidelines

## Project Structure & Module Organization
This repository is a Lua-based Neovim configuration. `init.lua` is the entry point and loads `lua/config/basic.lua`, `lua/config/lazy.lua`, and `lua/config/keymaps.lua` in that order. Keep load-order-sensitive settings in `lua/config/`, especially `mapleader` and bootstrap logic. Put plugin specs in `lua/plugins/*.lua`, one plugin or closely related plugin group per file. Version pins live in `lazy-lock.json`.

## Build, Test, and Development Commands
There is no build step; start Neovim to exercise the config.

- `nvim` boots the config and triggers `lazy.nvim` setup on first run.
- `nvim "+Lazy"` opens the plugin manager UI.
- `nvim "+Lazy sync" +qa` installs, cleans, and updates plugins to match `lazy-lock.json`.
- `nvim --headless "+checkhealth" +qa` runs Neovim health checks for tooling and provider issues.

If you touch Telescope native FZF support, ensure `make` is available because `telescope-fzf-native.nvim` uses it during install.

## Coding Style & Naming Conventions
Use Lua with 2-space indentation, `snake_case` locals, and descriptive module names such as `lua/plugins/telescope.lua`. Match existing style: short comments only when load order, compatibility, or plugin behavior is non-obvious. Prefer returning a `lazy.nvim` spec table from each plugin file and keep related setup grouped inside that module.

## Testing Guidelines
This repo does not include a formal automated test suite or coverage target. Validate changes by starting `nvim`, confirming the edited area loads without errors, and running `:checkhealth` for relevant subsystems. For plugin or LSP changes, also run `:Lazy sync` and test the affected workflow manually. If you change Rust test support, note that `cargo-nextest` is an expected dependency.

## Commit & Pull Request Guidelines
Recent history uses short, imperative subjects such as `hover doc keybinding` and occasional Conventional Commit prefixes like `feat: replace nvim-cmp with blink.cmp`. Follow that pattern: concise subject line, optional scope/prefix when useful, and one logical change per commit. Pull requests should explain the user-visible behavior change, list any required tools or migration steps, and include screenshots or terminal snippets when UI behavior changes.

## Configuration Tips
Use a Nerd Font-patched font such as JetBrains Mono for icon support. For GitHub Copilot account changes, remove `~/.config/github-copilot/` and re-authenticate.

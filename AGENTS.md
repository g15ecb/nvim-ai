# Repository Guidelines

## Project Structure & Module Organization
Configuration loads from `init.lua`, which wires `config.basic`, `config.lazy`, and `config.keymaps`. Core options live in `lua/config/basic.lua`, Lazy.nvim bootstrap in `lua/config/lazy.lua`, and leader mappings in `lua/config/keymaps.lua`. Plugin specs are split per topic under `lua/plugins/` (e.g., `telescope.lua`, `lsp.lua`), making it easy to enable/disable features in isolation. Lockfile `lazy-lock.json` pins plugin versions; update it only via Lazy commands. Keep screenshots or docs in `README.md` alongside text-only notes.

## Build, Test, and Development Commands
Run `nvim --headless "+Lazy sync" +qa` after changes to resolve new plugins and refresh the lockfile. Use `nvim --headless "+Lazy check" +qa` to verify plugin health and pending updates. For environment validation, run `nvim --headless "+checkhealth" +qa` and install any missing executables (`cargo-nextest`, `stylua`, `shfmt`, etc.). Launch `nvim` normally to confirm keymaps and UI behave as expected.

## Coding Style & Naming Conventions
Lua files use two-space indentation and UTF-8 ASCII. Prefer descriptive module names like `lsp.lua` or `basic.lua`; expose a single `return { ... }` table in plugin specs. Strings default to double quotes. Register keymaps with `vim.keymap.set` and include a `{ desc = "..." }` so Telescope discovers them. Use the built-in LSP formatter—call `<leader>F` or `:lua vim.lsp.buf.format()` before committing.

## Testing Guidelines
This repo relies on manual verification inside Neovim. Exercise new keymaps and commands in a fresh session with `nvim --clean -u init.lua` to isolate regressions. For Rust workflows, ensure `cargo-nextest` is installed to satisfy tooling expectations. Add lightweight scratch buffers or use `:messages` to capture notification output when debugging plugins.

## Commit & Pull Request Guidelines
Commits follow short, lower-case summaries (see `git log --oneline`). Use the imperative mood when possible (`add mason`, `fix telescope grep`). Include concise body details if context is non-obvious and mention tooling requirements when they change. Pull requests should describe visible behavior shifts, list new dependencies or Mason installers, and add before/after screenshots when UI elements change.

## Agent Setup Tips
Before contributing, run `:Mason` to confirm language servers and supporting tools are installed, then verify `<leader>F` triggers LSP formatting. If authentication-sensitive plugins (e.g., Copilot) misbehave, clear `~/.config/github-copilot/` and re-authenticate, as noted in `README.md`.

## Security & Configuration Tips
Never commit tokens or secrets. Copilot auth lives in `~/.config/github-copilot/`; clear it if authentication breaks. Use a Nerd Font for icons and keep the configuration path-agnostic so it works across platforms.

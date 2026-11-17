Use a font like JetBrains Mono with Nerd Font patch. Clone into `~/.config/nvim`.

For Rust tests, install `cargo-nextest`.

Language servers are configured for Rust, Lua, and Quint. Tree-sitter parsers cover Rust and Lua (`nvim-treesitter` `main`, which needs the `tree-sitter` CLI); Quint uses Vim syntax highlighting. Install `quint-language-server` separately for Quint LSP support. Formatting is handled by attached LSP clients. `<LocalLeader>` is `\`.

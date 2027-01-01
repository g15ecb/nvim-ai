Use a font like JetBrains Mono with Nerd Font patch. Clone into `~/.config/nvim`.

For Rust tests, install `cargo-nextest`.

Language servers are configured for Rust, Lua, and Quint. Tree-sitter parsers cover Rust and Lua (`nvim-treesitter` `main`, which needs the `tree-sitter` CLI); Quint uses Vim syntax highlighting. Install `quint-language-server` separately for Quint LSP support. Formatting is handled by attached LSP clients. `<LocalLeader>` is `\`.

## CodeGraph

Install the [CodeGraph CLI](https://github.com/colbymchenry/codegraph) on your PATH
(tested against 1.6.7). From a worktree without an index, run
`codegraph init --local-only` once at its root. Use `codegraph sync` after saving
changes if no watcher is running. These mappings query the current file's worktree
asynchronously. They never start an index or require a running AI agent.

| Normal mode | Action |
| --- | --- |
| `;ce` | Explore the symbol under the cursor |
| `;cc` | Jump to individual call sites |
| `;ci` | Inspect symbols affected by a change |
| `;cq` | Enter a free-text query, e.g. `how does leader election handle timeouts` |
| `;cs` | Read the index status |

Filter locations in Snacks, preview the source and press Enter to jump.
For exploration and free-text queries, press Ctrl-O for the full CodeGraph report
including call paths. Reports without usable locations open directly. Press
`q` to close a report or status split. Existing LSP mappings such as `;ca` are unchanged.

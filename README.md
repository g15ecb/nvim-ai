Use a font like Jetbrains Mono with Nerd Font patch. Clone into `~/.config/nvim`.

For the Rust test you need to install `cargo-nextest`.

Java support uses `mfussenegger/nvim-jdtls` and installs `jdtls` through Mason. Keep a local Java 21 runtime on your `PATH`; the Java LSP only auto-starts inside detected Maven/Gradle/git-backed projects, and formatting stays on `google-java-format`.

For Github Copilot, if you change users then delete `~/.config/github-copilot/` and go through auth again.

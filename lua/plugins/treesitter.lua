return {
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	config = function()
		require("nvim-treesitter.configs").setup({
			ensure_installed = {
				"c",
				"lua",
				"vim",
				"vimdoc",
				"java",
				"javascript",
				"python",
				"rust",
				"cpp",
				"bash",
				"fish",
				"toml",
				"json",
				"yaml",
				"go",
				"typst",
				"zig",
				"ocaml",
				"ocaml_interface"
			},
			highlight = {
				enable = true,
			},
			indent = {
				enable = true,
			},
			sync_install = true,
		})
	end,
	build = ":TSUpdate"
}

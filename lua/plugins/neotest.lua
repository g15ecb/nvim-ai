return {
	"nvim-neotest/neotest",
	config = function() -- need to use config vs. opts as the former is lazily done
		require("neotest").setup(
			{
				adapters = {
					require("neotest-python"),
					require("neotest-rust")
					--require("neotest-zig")({
					--	dap = {
					--		adapter = "lldb",
					--	}
					--})
				}
			})
	end,
	dependencies = {
		"nvim-neotest/nvim-nio",
		"nvim-lua/plenary.nvim",
		"antoinemadec/FixCursorHold.nvim",
		"nvim-treesitter/nvim-treesitter",
		"nvim-neotest/neotest-python",
		"rouge8/neotest-rust"
		--"lawrence-laz/neotest-zig"
	}
}

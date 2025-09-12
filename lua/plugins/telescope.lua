return {
	"nvim-telescope/telescope.nvim",
	dependencies = { "nvim-lua/plenary.nvim" },
	opts = {
		defaults = {
			path_display = { "smart" },
		},
		pickers = {
			find_files = {
				theme = "ivy",
				previewer = false,
			},
			file_browser = {
				theme = "ivy",
			},
			live_grep = {
				theme = "ivy",
			},
			buffers = {
				theme = "ivy",
				previewer = false,
			},
			git_branch = {
				theme = "ivy",
			},
			git_status = {
				theme = "ivy",
			},
			git_commits = {
				theme = "ivy",
			},
		}
	}
}

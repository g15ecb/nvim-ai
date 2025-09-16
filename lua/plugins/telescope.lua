return {
	"nvim-telescope/telescope.nvim",
	dependencies = {
		"nvim-lua/plenary.nvim",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
	},
	opts = {
		defaults = {
			path_display = { "smart" },
			-- Reduce overhead from icons
			color_devicons = false,
			disable_devicons = true,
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
		},
		extensions = {
			fzf = {
				fuzzy = true,
				case_mode = "smart_case",
				override_generic_sorter = true,
				override_file_sorter = true,
			},
		},
	},
	config = function(_, opts)
		local telescope = require("telescope")
		local previewers = require("telescope.previewers")
		local has_fd = vim.fn.executable("fd") == 1

		-- Skip preview for big files to avoid UI lag
		local builtin_maker = previewers.buffer_previewer_maker
		local function bigfile_maker(filepath, bufnr, _opts)
			filepath = vim.fn.expand(filepath)
			vim.loop.fs_stat(filepath, function(_, stat)
				if not stat or stat.size > 100 * 1024 then
					return -- no preview for files >100KB
				else
					builtin_maker(filepath, bufnr, _opts)
				end
			end)
		end

		opts.defaults = opts.defaults or {}
		opts.defaults.buffer_previewer_maker = bigfile_maker
		opts.defaults.file_ignore_patterns = opts.defaults.file_ignore_patterns
			or { "node_modules", "dist", "build", "target", "vendor", "%.lock" }

		-- Speed up grep: use rg with sensible defaults and ignores
		opts.defaults.vimgrep_arguments = {
			"rg",
			"--color=never",
			"--no-heading",
			"--with-filename",
			"--line-number",
			"--column",
			"--smart-case",
			"--hidden",
			"--glob",
			"!.git/*",
			"--glob",
			"!node_modules/*",
			"--glob",
			"!dist/*",
			"--glob",
			"!build/*",
			"--glob",
			"!target/*",
			"--glob",
			"!vendor/*",
		}

		-- Prefer fd for file search if available
		opts.pickers = opts.pickers or {}
		opts.pickers.find_files = opts.pickers.find_files or {}
		if has_fd then
			opts.pickers.find_files.find_command = {
				"fd", "--type", "f", "--hidden", "--strip-cwd-prefix",
				"--exclude", ".git",
				"--exclude", "node_modules",
				"--exclude", "dist",
				"--exclude", "build",
				"--exclude", "target",
				"--exclude", "vendor",
			}
		end

		-- Apply setup and load fzf extension if available
		telescope.setup(opts)
		pcall(function()
			telescope.load_extension("fzf")
		end)
	end,
}

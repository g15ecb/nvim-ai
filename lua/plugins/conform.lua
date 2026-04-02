return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	config = function()
		local uv = vim.uv or vim.loop
		local marker_file = ".nvim-format-on-save"

		local function path_exists(path)
			return uv.fs_stat(path) ~= nil
		end

		local function get_git_root(bufnr)
			local bufname = vim.api.nvim_buf_get_name(bufnr)
			if bufname == "" then
				return nil
			end

			local dir = vim.fn.fnamemodify(bufname, ":p:h")
			local prev = nil
			while dir ~= prev do
				if path_exists(dir .. "/.git") then
					return dir
				end
				prev = dir
				dir = vim.fn.fnamemodify(dir, ":h")
			end

			return nil
		end

		local function has_opt_in_marker(bufnr)
			local git_root = get_git_root(bufnr)
			if not git_root then
				return false
			end
			return path_exists(git_root .. "/" .. marker_file)
		end

		require("conform").setup({
			formatters_by_ft = {
				java = { "google-java-format" },
			},

			format_on_save = function(bufnr)
				if not has_opt_in_marker(bufnr) then
					return nil
				end

				return {
					timeout_ms = 500,
					lsp_format = "never",
				}
			end,
		})
	end,
}

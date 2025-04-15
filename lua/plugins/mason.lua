local on_attach = function(client, bufnr)
	vim.keymap.set('n', 'gD', vim.lsp.buf.declaration,
		{ noremap = true, silent = true, buffer = bufnr, desc = "Go to declaration" })
	vim.keymap.set('n', 'H', vim.lsp.buf.hover,
		{ noremap = true, silent = true, buffer = bufnr, desc = "Show Hover" })
	vim.keymap.set('n', '<space>r', vim.lsp.buf.rename,
		{ noremap = true, silent = true, buffer = bufnr, desc = "Rename" })
	vim.keymap.set('n', '<space>a', ":Lspsaga code_action<CR>",
		{ noremap = true, silent = true, buffer = bufnr, desc = "Code Action" })
end

-- at present these are only used when registering hooks for lsp, not installing - see below
local language_servers = {
	"yamlls",
	"jsonls",
	"terraformls",
	"rust_analyzer",
	"dockerls",
	"lua_ls",
	"clangd",
	"pyright",
	"gopls",
	"ruff",
	"denols",
	"gopls",
	"typos_lsp",
	"gleam",
	"clojure_lsp"
	--"typst_lsp"
}
return {
	{
		"williamboman/mason.nvim",
		-- for some reason, even using config, the following doesn't work
		opts = {
			--ensure_installed = language_servers,
		}
	},
	{ "williamboman/mason-lspconfig.nvim", opts = {} },
	{
		"neovim/nvim-lspconfig",
		config = function()
			local capabilities = require('cmp_nvim_lsp').default_capabilities()
			for _, lsp_svr in ipairs(language_servers) do
				require("lspconfig")[lsp_svr].setup {
					on_attach = on_attach,
					--flags = lsp_flags,
					capabilites = capabilities
				}
			end
		end
	},
	{
		'nvimdev/lspsaga.nvim',
		event = 'LspAttach', -- I added this, if it causes issues remove
		opts = {
			outline = {
				win_width = 50,
			},
			lightbulb = { enable = false, }
		}
	}
}

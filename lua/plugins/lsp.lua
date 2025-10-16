return {
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"williamboman/mason.nvim",
			"williamboman/mason-lspconfig.nvim",
			"hrsh7th/cmp-nvim-lsp",
			{ "folke/lazydev.nvim", ft = "lua", opts = {} },
		},
		config = function()
			if vim.g.__lsp_setup_done then
				return
			end
			-- mason: manage external LSP servers
			require("mason").setup()
			require("mason-lspconfig").setup({
				ensure_installed = {
					"lua_ls",
					--"pyright",
					"pyrefly",
					"rust_analyzer",
					--"gopls",
					--"ts_ls",
					"clangd",
					"zls",
					"jdtls",
				},
				automatic_installation = true,
			})

			-- Prefer the native vim.lsp.config workflow on Nvim 0.11+
			local has_modern_lsp = type(vim.lsp) == "table"
				and type(vim.lsp.config) == "table"
				and type(vim.lsp.enable) == "function"
			local lspconfig = has_modern_lsp and nil or require("lspconfig")
			local capabilities = require("cmp_nvim_lsp").default_capabilities()
			-- Keep current completion engine without adding a snippet plugin
			-- by disabling LSP snippet completion items.
			if capabilities and capabilities.textDocument and capabilities.textDocument.completion and capabilities.textDocument.completion.completionItem then
				capabilities.textDocument.completion.completionItem.snippetSupport = false
			end

			-- Keymaps are set globally on LspAttach in config/keymaps.lua

			local util = require("lspconfig.util")
			local mojo_root = util.root_pattern("mojo.project", ".git")
			local deno_root = util.root_pattern("deno.json", "deno.jsonc", "deno.lock", "import_map.json", "deps.ts")
			local node_root = util.root_pattern("package.json", "node_modules")
			if not has_modern_lsp then
				local configs = require("lspconfig.configs")
				if not configs.mojo then
					configs.mojo = {
						default_config = {
							cmd = { "mojo-lsp-server" },
							filetypes = { "mojo" },
							root_dir = mojo_root,
						},
					}
				end
			end

			-- Server-specific setups
			local servers = {
				lua_ls = {
					settings = {
						Lua = {
							workspace = {
								checkThirdParty = false,
							},
							telemetry = { enable = false },
							hint = { enable = true },
						},
					},
				},
				--pyright = {},
				rust_analyzer = {},
				gopls = {},
				denols = {
					root_dir = function(fname)
						local root = deno_root(fname)
						if root then
							return root
						end
						if node_root(fname) then
							return nil
						end
						-- Fall back to the buffer directory so single-file Deno scripts still attach.
						return util.path.dirname(fname)
					end,
					filetypes = {
						"typescript",
						"typescriptreact",
						"typescript.tsx",
						"javascript",
						"javascriptreact",
						"javascript.jsx",
					},
					single_file_support = false,
					init_options = {
						lint = true,
						unstable = false,
					},
				},
				-- Gleam LSP ships with the gleam compiler; install it via the system package manager.
				gleam = {},
				-- ocamllsp is distributed via opam; install manually with `opam install ocaml-lsp-server`.
				ocamllsp = {},
				-- Haskell Language Server is provided by ghcup or stack; install manually (e.g. `ghcup install hls`).
				hls = {},
				mojo = {
					cmd = { "mojo-lsp-server" },
					filetypes = { "mojo" },
					root_dir = mojo_root,
				},
			}

			for name, opts in pairs(servers) do
				local server_opts = vim.tbl_deep_extend("force", {}, opts or {}, {
					capabilities = capabilities,
				})
				-- on_attach handled globally via LspAttach autocmd
				if has_modern_lsp then
					vim.lsp.config(name, server_opts)
					vim.lsp.enable(name)
				else
					lspconfig[name].setup(server_opts)
				end
			end

			-- Deduplicate same-name clients per buffer (prevents double diagnostics)
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("LspDedupe", { clear = true }),
				callback = function(args)
					local new_client = vim.lsp.get_client_by_id(args.data.client_id)
					if not new_client then return end
					local bufnr = args.buf
					local root = (new_client.config and new_client.config.root_dir) or ""
					local same = {}
					local clients = (vim.lsp.get_clients and vim.lsp.get_clients({ bufnr = bufnr }))
					    or vim.lsp.get_active_clients({ bufnr = bufnr })
					for _, c in ipairs(clients or {}) do
						if c.id ~= new_client.id and c.name == new_client.name then
							local croot = (c.config and c.config.root_dir) or ""
							if croot == root then
								table.insert(same, c)
							end
						end
					end
					if #same > 0 then
						-- Keep the first existing, stop the newly attached duplicate
						vim.schedule(function()
							if new_client and not new_client.is_stopped() then
								new_client.stop()
							end
						end)
					end
				end,
			})

			vim.g.__lsp_setup_done = true

			-- Diagnostics and UI polish (avoid deprecated sign_define)
			vim.diagnostic.config({
				virtual_text = { prefix = "●", spacing = 2 },
				severity_sort = true,
				float = { border = "rounded", source = "if_many" },
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = " ",
						[vim.diagnostic.severity.WARN]  = " ",
						[vim.diagnostic.severity.HINT]  = " ",
						[vim.diagnostic.severity.INFO]  = " ",
					},
				},
				underline = true,
				update_in_insert = false,
			})

			local handlers = vim.lsp.handlers
			handlers["textDocument/hover"] = vim.lsp.with(handlers.hover, { border = "rounded" })
			handlers["textDocument/signatureHelp"] = vim.lsp.with(handlers.signature_help,
				{ border = "rounded" })
		end,
	},
}

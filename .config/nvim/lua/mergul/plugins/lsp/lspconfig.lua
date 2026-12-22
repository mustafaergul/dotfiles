return {
	{
		"williamboman/mason.nvim",
		lazy = false,
		dependencies = {
			"williamboman/mason-lspconfig.nvim",
			"WhoIsSethDaniel/mason-tool-installer.nvim",
		},
		config = function()
			local mason = require("mason")
			local mason_lspconfig = require("mason-lspconfig")
			local mason_tool_installer = require("mason-tool-installer")

			-- Mason setup
			mason.setup({
				ui = {
					icons = {
						package_installed = "✓",
						package_pending = "➜",
						package_uninstalled = "✗",
					},
				},
			})

			-- Ensure LSP servers are installed
			mason_lspconfig.setup({
				-- mason-lspconfig v2 auto-enables every installed server. standardrb is
				-- installed as a formatter (mason-tool-installer) and must not also run
				-- as an LSP: its diagnostics are muted globally and duplicate ruby_lsp.
				automatic_enable = { exclude = { "standardrb" } },
				ensure_installed = {
					-- "ruby_lsp", this causes duplicate
					-- "standardrb",
					"ts_ls",
					"glint",
					"tailwindcss",
					"html",
					"cssls",
				},
			})

			-- Ensure tools are installed
			mason_tool_installer.setup({
				ensure_installed = {
					"prettier", -- prettier formatter
					"eslint_d", -- javascript/typescript linter
					"standardrb", -- javascript/typescript linter
				},
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		lazy = false,
		dependencies = {
			"hrsh7th/cmp-nvim-lsp",
			{ "antosha417/nvim-lsp-file-operations", config = true },
			{ "folke/neodev.nvim", opts = {} },
		},
		config = function()
			local capabilities = require("cmp_nvim_lsp").default_capabilities()

			-- Keybindings for LSP functionality
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("UserLspConfig", {}),
				callback = function(ev)
					vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf, silent = true })
				end,
			})

			-- Server-specific configurations
			local servers = {
				ts_ls = {
					-- vim.lsp.config root_dir signature is (bufnr, on_dir); call on_dir with the resolved root.
					root_dir = function(bufnr, on_dir)
						local fname = vim.api.nvim_buf_get_name(bufnr)
						local util = require("lspconfig.util")
						-- Check for client/tsconfig.json first
						local client_tsconfig = util.root_pattern("client/tsconfig.json")(fname)
						if client_tsconfig then
							on_dir(client_tsconfig .. "/client")
							return
						end
						-- Fall back to default behavior
						on_dir(util.root_pattern("package.json", "tsconfig.json", ".git")(fname))
					end,
					init_options = {
						preferences = {
							disableSuggestions = true, -- kills suggestion diagnostics
						},
						diagnostics = {
							ignoredCodes = { 80001, 6133, 7027, 7016 }, -- optional, silence more tsserver noise
						},
					},
					handlers = {
						["textDocument/publishDiagnostics"] = function() end, -- ← FULLY DISABLES LSP DIAGNOSTICS
					},
				},
				glint = {
					-- Volar-based glint (@glint/ember-tsc 1.6+) requires an explicit
					-- transport flag; lspconfig's default cmd omits it, so the server
					-- crashes with "Connection input stream is not set".
					cmd = function(dispatchers, config)
						local cmd = "glint-language-server"
						if config and config.root_dir then
							local local_cmd = vim.fs.joinpath(config.root_dir, "node_modules/.bin", cmd)
							if vim.fn.executable(local_cmd) == 1 then
								cmd = local_cmd
							end
						end
						return vim.lsp.rpc.start({ cmd, "--stdio" }, dispatchers)
					end,
				},
				-- C/C/C++/Objective-C. Uses Apple's clangd from Xcode (/usr/bin/clangd),
				-- which knows the macOS SDK, rather than a generic Mason/LLVM build.
				clangd = {
					cmd = {
						"clangd",
						"--background-index", -- index the whole project for gd/gr across files
						"--clang-tidy", -- extra lint diagnostics
						"--completion-style=detailed",
					},
					-- options.lua mutes publishDiagnostics for all servers; opt clangd back in.
					handlers = {
						["textDocument/publishDiagnostics"] = vim.lsp.diagnostic.on_publish_diagnostics,
					},
				},
				ruby_lsp = {
					cmd = { vim.fn.expand("~/.rbenv/shims/ruby-lsp") },
					init_options = {
						enabledFeatures = {
							diagnostics = true,
							formatting = nil,
						},
						linters = { "standard" },
						addonSettings = {
							["Ruby LSP Rails"] = {
								enablePendingMigrationsPrompt = false,
							},
						},
					},
				},
			}

			-- Apply server configurations via the native vim.lsp.config API (nvim 0.11+).
			-- vim.lsp.config merges over nvim-lspconfig's bundled lsp/<server>.lua base.
			for server, config in pairs(servers) do
				vim.lsp.config(server, vim.tbl_extend("force", {
					capabilities = capabilities,
				}, config))
				vim.lsp.enable(server)
			end
		end,
	},
}

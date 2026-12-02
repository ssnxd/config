-- LSP, completion, formatting, and snippets configuration
-- Modern setup using Neovim 0.12+ native LSP APIs

local web_filetypes = {
	css = true,
	html = true,
	javascript = true,
	javascriptreact = true,
	json = true,
	jsonc = true,
	scss = true,
	typescript = true,
	typescriptreact = true,
}

local function web_lsp_format(bufnr)
	return web_filetypes[vim.bo[bufnr].filetype] and "never" or "fallback"
end

return {
	---------------------------------------------------------------------------
	-- Mason (LSP servers & external tools manager)
	---------------------------------------------------------------------------
	{
		"williamboman/mason.nvim",
		build = ":MasonUpdate",
		cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonLog" },
		config = function()
			require("mason").setup({
				ui = {
					border = "single",
					icons = {
						package_installed = "✓",
						package_pending = "➜",
						package_uninstalled = "✗",
					},
				},
			})
		end,
	},

	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = { "williamboman/mason.nvim" },
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = {
					"lua_ls", -- Lua
					"ts_ls", -- TypeScript/JavaScript
					"jsonls", -- JSON
					"cssls", -- CSS
					"gopls", -- Go
					"html", -- HTML
				},
				-- Enable only the servers listed in vim.lsp.enable below. Otherwise every
				-- installed Mason package with an LSP config starts (biome, oxfmt, stylua).
				automatic_enable = false,
			})
		end,
	},

	---------------------------------------------------------------------------
	-- Auto-install external formatters and linters
	---------------------------------------------------------------------------
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		event = "VeryLazy",
		dependencies = { "williamboman/mason.nvim" },
		config = function()
			require("mason-tool-installer").setup({
				ensure_installed = {
					-- Lua
					"stylua",
					-- Web Development
					"biome",
					"oxfmt",
					"prettierd",
					"prettier",
					-- Go
					"gofumpt",
					"goimports",
				},
				run_on_start = true,
				start_delay = 0,
				debounce_hours = 12,
			})
		end,
	},

	---------------------------------------------------------------------------
	-- Code formatting (Conform.nvim)
	---------------------------------------------------------------------------
	{
		"stevearc/conform.nvim",
		event = { "BufWritePre" },
		cmd = { "ConformInfo" },
		keys = {
			{
				"<leader>F",
				function()
					require("conform").format({ async = true, lsp_format = web_lsp_format(0) })
				end,
				mode = { "n", "v" },
				desc = "Format buffer / range",
			},
		},
		config = function()
			local conform = require("conform")

			local web_formatters = { "biome", "oxfmt", "prettierd", "prettier", stop_after_first = true }

			conform.setup({
				formatters_by_ft = {
					lua = { "stylua" },
					javascript = web_formatters,
					typescript = web_formatters,
					javascriptreact = web_formatters,
					typescriptreact = web_formatters,
					json = web_formatters,
					jsonc = web_formatters,
					css = web_formatters,
					scss = web_formatters,
					html = web_formatters,
					go = { "goimports", "gofumpt" },
				},
				default_format_opts = {
					lsp_format = "fallback",
					timeout_ms = 800,
				},
				format_on_save = function(bufnr)
					return {
						timeout_ms = 800,
						lsp_format = web_lsp_format(bufnr),
						bufnr = bufnr,
					}
				end,
				formatters = {
					biome = { require_cwd = true },
					oxfmt = { require_cwd = true },
					prettierd = { require_cwd = true },
					prettier = { require_cwd = true },
				},
				notify_on_error = true,
				log_level = vim.log.levels.ERROR,
			})
		end,
	},

	---------------------------------------------------------------------------
	-- Modern completion engine (blink.cmp)
	---------------------------------------------------------------------------
	-- Types for the nvim API (vim.*) and installed plugins in lua_ls, loaded
	-- only for Lua files. Replaces the old hand-written .luarc.json.
	{
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
			},
		},
	},

	{
		"saghen/blink.cmp",
		event = { "InsertEnter", "CmdlineEnter" }, -- also loads with nvim-lspconfig
		version = "1.*",
		dependencies = {
			"rafamadriz/friendly-snippets",
		},
		config = function()
			require("blink.cmp").setup({
				keymap = {
					preset = "default",
					["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
					["<C-e>"] = { "hide" },
					["<C-y>"] = { "select_and_accept" },
					["<C-p>"] = { "select_prev", "fallback" },
					["<C-n>"] = { "select_next", "fallback" },
					["<C-u>"] = { "scroll_documentation_up", "fallback" },
					["<C-d>"] = { "scroll_documentation_down", "fallback" },
				},
				appearance = {
					use_nvim_cmp_as_default = true,
					nerd_font_variant = "mono",
					kind_icons = {
						Text = "󰉿",
						Method = "󰊕",
						Function = "󰊕",
						Constructor = "󰒓",
						Field = "󰜢",
						Variable = "󰆦",
						Property = "󰖷",
						Class = "󱡠",
						Interface = "󱡠",
						Struct = "󱡠",
						Module = "󰅩",
						Unit = "󰪚",
						Value = "󰦨",
						Enum = "󰦨",
						EnumMember = "󰦨",
						Keyword = "󰻾",
						Constant = "󰏿",
						Snippet = "󱄽",
						Color = "󰏘",
						File = "󰈔",
						Reference = "󰬲",
						Folder = "󰉋",
						Event = "󱐋",
						Operator = "󰪚",
						TypeParameter = "󰬛",
					},
				},
				sources = {
					default = { "lazydev", "lsp", "path", "snippets", "buffer" },
					providers = {
						-- Module and plugin names in require() calls, ranked above LSP items.
						lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
					},
				},
				cmdline = {
					sources = { "buffer", "cmdline" },
				},
				completion = {
					accept = {
						auto_brackets = { enabled = true },
					},
					menu = {
						draw = {
							treesitter = { "lsp" },
							columns = {
								{ "label", "label_description", gap = 1 },
								{ "kind_icon", "kind" },
							},
						},
					},
					documentation = {
						auto_show = true,
						auto_show_delay_ms = 200,
					},
					ghost_text = { enabled = false },
				},
				signature = { enabled = true },
				-- Use native vim.snippet support
				snippets = {
					preset = "default",
				},
			})
		end,
	},

	---------------------------------------------------------------------------
	-- JSON Schema store
	---------------------------------------------------------------------------
	{
		"b0o/schemastore.nvim",
		lazy = true,
	},

	---------------------------------------------------------------------------
	-- Core LSP configuration (modern vim.lsp.config + LspAttach API)
	---------------------------------------------------------------------------
	{
		"neovim/nvim-lspconfig",
		-- After the first screen is drawn. vim.lsp.enable() also attaches the
		-- servers to buffers that were opened before it ran.
		event = "VeryLazy",
		dependencies = {
			"williamboman/mason-lspconfig.nvim",
			"saghen/blink.cmp",
			"b0o/schemastore.nvim",
			"stevearc/conform.nvim",
			"ibhagwan/fzf-lua",
		},
		config = function()
			local cmp_caps = require("blink.cmp").get_lsp_capabilities()

			-----------------------------------------------------------------------
			-- Global LspAttach autocmd (replaces per-server on_attach)
			-----------------------------------------------------------------------
			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					local client = vim.lsp.get_client_by_id(args.data.client_id)
					local bufnr = args.buf
					local fzf = require("fzf-lua")

					local map = function(mode, lhs, rhs, desc)
						vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
					end

					-------------------------------------------------------------------
					-- LSP Navigation (using fzf-lua for enhanced UX)
					-------------------------------------------------------------------
					map("n", "gd", fzf.lsp_definitions, "Goto Definition")
					map("n", "gD", fzf.lsp_declarations, "Goto Declaration")
					map("n", "gi", fzf.lsp_implementations, "Goto Implementation")
					map("n", "gt", fzf.lsp_typedefs, "Goto Type Definition")
					map("n", "gr", fzf.lsp_references, "References")

					-------------------------------------------------------------------
					-- Core LSP functionality
					-------------------------------------------------------------------
					map("n", "<F2>", vim.lsp.buf.rename, "Rename Symbol")
					map({ "n", "v" }, "<leader>ca", fzf.lsp_code_actions, "Code Actions")

					-------------------------------------------------------------------
					-- Diagnostics
					-------------------------------------------------------------------
					map("n", "<leader>l", vim.diagnostic.open_float, "Show Line Diagnostics")
					map("n", "<leader>ld", fzf.diagnostics_document, "Document Diagnostics")
					map("n", "<leader>lw", fzf.diagnostics_workspace, "Workspace Diagnostics")

					-------------------------------------------------------------------
					-- Symbol navigation
					-------------------------------------------------------------------
					map("n", "<leader>ds", fzf.lsp_document_symbols, "Document Symbols")
					map("n", "<leader>ws", fzf.lsp_workspace_symbols, "Workspace Symbols")
					map("n", "<leader>wS", fzf.lsp_live_workspace_symbols, "Live Workspace Symbols")

					-------------------------------------------------------------------
					-- LSP Finder - unified view of definitions, references, etc.
					-------------------------------------------------------------------
					map("n", "<leader>lf", fzf.lsp_finder, "LSP Finder (All Locations)")

					-------------------------------------------------------------------
					-- Call hierarchy
					-------------------------------------------------------------------
					map("n", "<leader>ci", fzf.lsp_incoming_calls, "Incoming Calls")
					map("n", "<leader>co", fzf.lsp_outgoing_calls, "Outgoing Calls")

					-------------------------------------------------------------------
					-- Signature help (insert-mode <C-s> is built in)
					-------------------------------------------------------------------
					map("n", "<C-s>", vim.lsp.buf.signature_help, "Signature Help")
					map("n", "<leader>ls", vim.lsp.buf.signature_help, "Code Signatures")

					-------------------------------------------------------------------
					-- Inlay hints toggle
					-------------------------------------------------------------------
					if client and client:supports_method("textDocument/inlayHint") then
						vim.lsp.inlay_hint.enable(false, { bufnr = bufnr })
						map("n", "<leader>th", function()
							local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr })
							vim.lsp.inlay_hint.enable(not enabled, { bufnr = bufnr })
						end, "Toggle Inlay Hints")
					end
				end,
			})

			-----------------------------------------------------------------------
			-- Language server configurations (using native vim.lsp.config API)
			-----------------------------------------------------------------------

			-- Lua language server
			vim.lsp.config("lua_ls", {
				capabilities = cmp_caps,
				settings = {
					Lua = {
						runtime = { version = "LuaJIT" },
						-- lazydev.nvim adds the nvim runtime and plugin types for nvim
						-- config files; rex/.luarc.json does the same for Rex.
						workspace = { checkThirdParty = false },
						completion = { callSnippet = "Replace" },
						hint = { enable = true },
					},
				},
			})

			-- TypeScript/JavaScript language server
			vim.lsp.config("ts_ls", {
				capabilities = cmp_caps,
				settings = {
					typescript = {
						inlayHints = {
							includeInlayParameterNameHints = "all",
							includeInlayParameterNameHintsWhenArgumentMatchesName = false,
							includeInlayFunctionParameterTypeHints = true,
							includeInlayVariableTypeHints = true,
							includeInlayPropertyDeclarationTypeHints = true,
							includeInlayFunctionLikeReturnTypeHints = true,
							includeInlayEnumMemberValueHints = true,
						},
					},
					javascript = {
						inlayHints = {
							includeInlayParameterNameHints = "all",
							includeInlayParameterNameHintsWhenArgumentMatchesName = false,
							includeInlayFunctionParameterTypeHints = true,
							includeInlayVariableTypeHints = true,
							includeInlayPropertyDeclarationTypeHints = true,
							includeInlayFunctionLikeReturnTypeHints = true,
							includeInlayEnumMemberValueHints = true,
						},
					},
				},
			})

			-- JSON language server with schema support
			vim.lsp.config("jsonls", {
				capabilities = cmp_caps,
				settings = {
					json = {
						schemas = (function()
							local ok, schemastore = pcall(require, "schemastore")
							return ok and schemastore.json.schemas() or {}
						end)(),
						validate = { enable = true },
					},
				},
			})

			-- CSS language server
			vim.lsp.config("cssls", {
				capabilities = cmp_caps,
				settings = {
					css = {
						validate = true,
						lint = { unknownAtRules = "ignore" },
					},
				},
			})

			-- Go language server
			vim.lsp.config("gopls", {
				capabilities = cmp_caps,
				settings = {
					gopls = {
						analyses = { unusedparams = true },
						staticcheck = true,
						gofumpt = true,
						hints = {
							assignVariableTypes = true,
							compositeLiteralFields = true,
							compositeLiteralTypes = true,
							constantValues = true,
							functionTypeParameters = true,
							parameterNames = true,
							rangeVariableTypes = true,
						},
					},
				},
			})

			-- HTML language server
			vim.lsp.config("html", {
				capabilities = cmp_caps,
				settings = {
					html = {
						format = {
							templating = true,
							wrapLineLength = 120,
							wrapAttributes = "auto",
						},
						hover = {
							documentation = true,
							references = true,
						},
					},
				},
			})

			-----------------------------------------------------------------------
			-- Enable all configured servers
			-----------------------------------------------------------------------
			vim.lsp.enable({ "lua_ls", "ts_ls", "jsonls", "cssls", "gopls", "html" })

			-----------------------------------------------------------------------
			-- Diagnostics UI configuration
			-----------------------------------------------------------------------
			vim.diagnostic.config({
				virtual_text = {
					spacing = 4,
					source = "if_many",
					prefix = "●",
				},
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = "✘",
						[vim.diagnostic.severity.WARN] = "▲",
						[vim.diagnostic.severity.HINT] = "⚑",
						[vim.diagnostic.severity.INFO] = "»",
					},
				},
				underline = true,
				update_in_insert = false,
				severity_sort = true,
				float = {
					border = "single",
					source = true,
					header = "",
					prefix = "",
				},
			})
		end,
	},
}

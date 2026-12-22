-- Diagnostic display. Neovim 0.11+ turns virtual text off by default, so it is
-- re-enabled here. Diagnostics refresh on leaving insert mode, not per keystroke:
-- ruby_lsp reports half-typed lines as syntax errors spanning the rest of the
-- expression, which undercurled whole blocks while typing.
vim.diagnostic.config({
	-- inline message at the end of the offending line
	virtual_text = {
		spacing = 2,
		prefix = "●",
		source = "if_many", -- show the source only when more than one reports on the line
	},
	severity_sort = true,
	float = { border = "rounded", source = "if_many" },
})

return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	dependencies = {
		{ "windwp/nvim-ts-autotag", opts = {} },
	},
	config = function()
		require("nvim-treesitter").install({
			"ruby", "glimmer", "glimmer_typescript", "glimmer_javascript",
			"typescript", "tsx", "javascript", "html", "css", "graphql",
			"c", "lua", "vim", "vimdoc", "query", "json", "yaml",
			"markdown", "markdown_inline", "gitignore", "dockerfile",
		})

		local regex_syntax = { ruby = true, javascript = true, typescript = true }
		vim.api.nvim_create_autocmd("FileType", {
			callback = function(event)
				local lang = vim.treesitter.language.get_lang(event.match)
				if not lang or not vim.treesitter.language.add(lang) then
					return
				end
				if vim.treesitter.query.get(lang, "highlights") then
					vim.treesitter.start(event.buf, lang)
					if regex_syntax[event.match] then
						vim.bo[event.buf].syntax = "ON"
					end
				end
				if vim.treesitter.query.get(lang, "indents") then
					vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end,
		})
	end,
}

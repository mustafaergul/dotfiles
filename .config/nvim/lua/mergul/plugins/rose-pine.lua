return {
	"rose-pine/neovim",
	name = "rose-pine",
	priority = 1000,
	config = function()
		require("rose-pine").setup({
			highlight_groups = {
				-- brighter visual selection (default highlight_med is too dim)
				Visual = { bg = "highlight_high", inherit = false },
				VisualNOS = { bg = "highlight_high", inherit = false },
			},
		})

		local function ColorMyPencils(color)
			color = color or "rose-pine"
			vim.cmd.colorscheme(color)
		end

		ColorMyPencils()
	end,
}

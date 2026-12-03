-- nvim-treesitter `main` branch (the `master` branch is frozen and breaks on
-- Neovim 0.12). Building parsers requires the `tree-sitter` CLI
-- (`brew install tree-sitter-cli`). Unlike `master`, there is no
-- `auto_install`: add new languages to the list below.
return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		require("nvim-treesitter").install({
			"bash",
			"dockerfile",
			"git_rebase",
			"go",
			"html",
			"javascript",
			"json",
			"lua",
			"markdown",
			"python",
			"ruby",
			"sql",
			"toml",
			"terraform",
			"yaml",
			"helm",
		})

		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
			callback = function(args)
				if args.match == "gitcommit" then
					return
				end
				if pcall(vim.treesitter.start, args.buf) then
					vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
				end
			end,
		})
	end,
}

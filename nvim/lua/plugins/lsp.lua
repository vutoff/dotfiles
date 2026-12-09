-- LSP clients and completion. Server configuration, the LSP keymaps and the
-- jump menu live in `lua/config/lsp.lua`.
return {
	"neovim/nvim-lspconfig",
	"williamboman/mason.nvim",
	{
		-- Completion menu. It opens while you type and reads from the language
		-- server, file paths and words in the buffer.
		"saghen/blink.cmp",
		-- A release tag makes blink download its prebuilt fuzzy matcher.
		version = "1.*",
		opts = {
			-- Up/Down or <C-n>/<C-p> move, <CR> accepts, <C-e> closes,
			-- <C-space> opens the menu by hand.
			keymap = {
				preset = "enter",
				-- <Tab> stays with Copilot.
				["<Tab>"] = false,
				["<S-Tab>"] = false,
			},
			completion = {
				-- Nothing is selected until you move, so <CR> still makes a new line.
				list = { selection = { preselect = false, auto_insert = true } },
				documentation = { auto_show = true, auto_show_delay_ms = 300 },
			},
			signature = { enabled = true },
			sources = {
				default = { "lsp", "path", "buffer" },
			},
		},
	},
}

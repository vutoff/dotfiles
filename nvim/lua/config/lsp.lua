-- Native LSP Configuration
local opts = { noremap = true, silent = true }
vim.keymap.set("n", "<space>e", vim.diagnostic.open_float, opts)
vim.keymap.set("n", "[d", function()
	vim.diagnostic.jump({ count = -1, float = true })
end, opts)
vim.keymap.set("n", "]d", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, opts)
vim.keymap.set("n", "<space>q", vim.diagnostic.setloclist, opts)

-- Show the error under the cursor in a popup. It opens when the cursor rests
-- on the marked text for `updatetime` (250 ms, set in `options.lua`) and
-- closes when the cursor moves.
vim.api.nvim_create_autocmd("CursorHold", {
	group = vim.api.nvim_create_augroup("user_diagnostic_float", { clear = true }),
	callback = function()
		-- Leave an open popup alone, for example the hover docs from `K`.
		for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
			if vim.api.nvim_win_get_config(win).relative ~= "" then
				return
			end
		end
		vim.diagnostic.open_float({
			scope = "cursor",
			focusable = false,
			border = "rounded",
			source = "if_many",
		})
	end,
})

-- Jump menu. `<C-b>j` opens it at the cursor with the first entry selected.
-- Move with Up/Down or <C-n>/<C-p>, pick with <CR>, close with <Esc>. Each
-- entry also shows the direct key for the same jump.
local jump_menu = {
	{ "Definition", "gd", "<Cmd>lua vim.lsp.buf.definition()<CR>" },
	{ "Type definition", "<space>D", "<Cmd>lua vim.lsp.buf.type_definition()<CR>" },
	{ "Declaration", "gD", "<Cmd>lua vim.lsp.buf.declaration()<CR>" },
	{ "Implementation", "gi", "<Cmd>lua vim.lsp.buf.implementation()<CR>" },
	{ "References", "gr", "<Cmd>lua vim.lsp.buf.references()<CR>" },
	{ "Symbols in file", "gO", "<Cmd>lua vim.lsp.buf.document_symbol()<CR>" },
	{ "Hover docs", "K", "<Cmd>lua vim.lsp.buf.hover()<CR>" },
	-- `<C-o>` moves back through the jump list, so it also undoes a jump.
	{ "Go back", "<C-o>", "<C-o>" },
}
for _, item in ipairs(jump_menu) do
	local label, key, rhs = unpack(item)
	-- The terminal popup menu does not show menu shortcut text, so the key is
	-- part of the label, padded into a column.
	local text = ("%-17s%s"):format(label, key)
	vim.cmd(("anoremenu <silent> ]LspJump.%s %s"):format(vim.fn.escape(text, " ."), rhs))
end

-- Map the LSP keys in every buffer that a language server attaches to.
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
	callback = function(args)
		local bufnr = args.buf
		-- Copilot attaches to every buffer as an LSP client, but it cannot jump.
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client and client.name == "GitHub Copilot" then
			return
		end

		-- Mappings.
		-- See `:help vim.lsp.*` for documentation on any of the below functions
		local bufopts = { noremap = true, silent = true, buffer = bufnr }
		vim.keymap.set("n", "gD", vim.lsp.buf.declaration, bufopts)
		vim.keymap.set("n", "gd", vim.lsp.buf.definition, bufopts)
		vim.keymap.set("n", "K", vim.lsp.buf.hover, bufopts)
		vim.keymap.set("n", "gi", vim.lsp.buf.implementation, bufopts)
		vim.keymap.set("n", "<C-k>", vim.lsp.buf.signature_help, bufopts)
		vim.keymap.set("n", "<space>wa", vim.lsp.buf.add_workspace_folder, bufopts)
		vim.keymap.set("n", "<space>wr", vim.lsp.buf.remove_workspace_folder, bufopts)
		vim.keymap.set("n", "<space>wl", function()
			print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
		end, bufopts)
		vim.keymap.set("n", "<space>D", vim.lsp.buf.type_definition, bufopts)
		vim.keymap.set("n", "<space>rn", vim.lsp.buf.rename, bufopts)
		vim.keymap.set("n", "<space>ca", vim.lsp.buf.code_action, bufopts)
		vim.keymap.set("n", "gr", vim.lsp.buf.references, bufopts)
		vim.keymap.set("n", "<space>f", function()
			vim.lsp.buf.format({ async = true })
		end, bufopts)
		-- <Down> selects the first entry, so <CR> alone jumps to the definition.
		vim.keymap.set("n", "<C-b>j", "<Cmd>popup ]LspJump<CR><Down>", bufopts)
	end,
})

-- Ruff LSP (lint and format only: it has no completion and no definitions)
vim.lsp.config.ruff = {
	init_options = {
		settings = {
			args = { "--line-length=120" },
			lineLength = 120,
		},
	},
}

-- Basedpyright LSP (Python completion, definitions, references)
vim.lsp.config.basedpyright = {
	settings = {
		basedpyright = {
			analysis = {
				-- The default mode, "recommended", reports far more warnings.
				typeCheckingMode = "standard",
			},
		},
	},
}

-- Terraform LSP. After the first edit of a `.tfvars` file, terraform-ls 0.39.1
-- reports each variable as "Unexpected attribute", also when a `variable`
-- block declares it. Drop that error for `.tfvars` files. Syntax errors stay.
vim.lsp.config.terraformls = {
	handlers = {
		["textDocument/publishDiagnostics"] = function(err, result, ctx)
			if result and result.uri:match("%.tfvars$") then
				result.diagnostics = vim.tbl_filter(function(d)
					return not vim.startswith(d.message, "Unexpected attribute")
				end, result.diagnostics)
			end
			vim.lsp.diagnostic.on_publish_diagnostics(err, result, ctx)
		end,
	},
}

-- Start the LSP servers with error handling
local function start_lsp_server(server_name)
	local success, err = pcall(vim.lsp.enable, server_name)
	if not success then
		vim.notify("Failed to start " .. server_name .. ": " .. tostring(err), vim.log.levels.WARN)
	end
end

start_lsp_server("ruff")
start_lsp_server("basedpyright")
start_lsp_server("terraformls")
start_lsp_server("gopls")
start_lsp_server("ruby_lsp")
start_lsp_server("vtsls")

-- Autoformat Terraform files on save. terraform-ls runs `terraform fmt`, and
-- that can take more than 1 second on a large file with a syntax error. The
-- default wait is 1 second, so that case showed "[LSP][terraformls] timeout".
vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = { "*.tf", "*.tfvars" },
	callback = function()
		vim.lsp.buf.format({ timeout_ms = 5000 })
	end,
})

local function setup_lsp_diags()
	vim.lsp.handlers["textDocument/publishDiagnostics"] = vim.lsp.with(vim.lsp.diagnostic.on_publish_diagnostics, {
		virtual_text = false,
		signs = true,
		update_in_insert = false,
		underline = true,
	})
end

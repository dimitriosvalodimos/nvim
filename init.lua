local g, opt = vim.g, vim.opt

g.mapleader = " "
opt.clipboard:append("unnamedplus")
opt.confirm = true
opt.cursorline = true
opt.foldenable = false
opt.ignorecase = true
opt.inccommand = "split"
opt.jumpoptions = "stack"
opt.laststatus = 3
opt.number = true
opt.relativenumber = true
opt.scrolloff = 8
opt.shiftround = true
opt.shiftwidth = 0
opt.sidescrolloff = 8
opt.signcolumn = "yes"
opt.smartcase = true
opt.softtabstop = -1
opt.spell = true
opt.spelllang = { "en_us", "de" }
opt.spelloptions = { "camel" }
opt.splitbelow = true
opt.splitkeep = "screen"
opt.splitright = true
opt.tabstop = 2
opt.termguicolors = true
opt.undofile = true
opt.undolevels = 10000
opt.updatetime = 200
opt.wrap = false
opt.writebackup = false

vim.cmd("packadd cfilter")
vim.cmd("packadd nohlsearch")
vim.cmd("packadd nvim.difftool")

local gh = function(repo)
	return "https://github.com/" .. repo
end

vim.api.nvim_create_autocmd("ColorScheme", {
	callback = function()
		for _, group in ipairs({ "Normal", "NormalNC", "EndOfBuffer" }) do
			local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
			hl.bg = nil
			hl.ctermbg = nil
			vim.api.nvim_set_hl(0, group, hl)
		end
	end,
})

vim.cmd("colorscheme default")

vim.api.nvim_create_autocmd("PackChanged", {
	callback = function(ev)
		local name = ev.data.spec.name
		local kind = ev.data.kind
		if kind ~= "install" and kind ~= "update" then
			return
		end
		if name == "nvim-treesitter" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
			return
		end
	end,
})

vim.pack.add({ { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" } })
local function treesitter_try_attach(buf, language)
	if not vim.api.nvim_buf_is_loaded(buf) then
		return
	end
	if vim.treesitter.language.get_lang(vim.bo[buf].filetype) ~= language then
		return
	end
	if not vim.treesitter.language.add(language) then
		return
	end
	vim.treesitter.start(buf, language)
	if vim.treesitter.query.get(language, "indents") then
		vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
	end
end
local parsers = {
	"bash",
	"css",
	"diff",
	"fish",
	"gleam",
	"html",
	"javascript",
	"jsdoc",
	"json",
	"json5",
	"lua",
	"luadoc",
	"python",
	"query",
	"regex",
	"sql",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
}
local ts = require("nvim-treesitter")
ts.install(parsers)
local available_parsers = ts.get_available()
vim.api.nvim_create_autocmd("FileType", {
	callback = function(args)
		local buf, filetype = args.buf, args.match
		local language = vim.treesitter.language.get_lang(filetype)
		if not language then
			return
		end
		local installed_parsers = ts.get_installed("parsers")
		if vim.tbl_contains(installed_parsers, language) then
			treesitter_try_attach(buf, language)
		elseif vim.tbl_contains(available_parsers, language) then
			ts.install(language):await(vim.schedule_wrap(function(err, success)
				if err or not success then
					return
				end
				treesitter_try_attach(buf, language)
			end))
		else
			treesitter_try_attach(buf, language)
		end
	end,
})

vim.pack.add({ gh("folke/which-key.nvim") })
local wk = require("which-key")

vim.pack.add({ { src = gh("Saghen/blink.cmp"), version = "v1.10.2" } })
local blink = require("blink.cmp")
blink.setup({
	keymap = {
		preset = "enter",
		["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
		["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
	},
	completion = {
		list = {
			selection = {
				preselect = false,
				auto_insert = false,
			},
		},
		ghost_text = {
			enabled = true,
			show_without_menu = false,
		},
	},
})

vim.pack.add({ gh("stevearc/oil.nvim") })
require("oil").setup({
	default_file_explorer = true,
	view_options = {
		show_hidden = true,
	},
})
vim.keymap.set("n", "-", "<cmd>Oil<cr>")

vim.pack.add({ gh("lewis6991/gitsigns.nvim") })
local gitsigns = require("gitsigns")
gitsigns.setup({
	on_attach = function(bufnr)
		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, {
				buffer = bufnr,
				desc = desc,
			})
		end
		map("]h", function()
			gs.nav_hunk("next")
		end, "Next hunk")
		map("[h", function()
			gs.nav_hunk("prev")
		end, "Previous hunk")
	end,
})

vim.pack.add({
	gh("nvim-mini/mini.ai"),
	gh("nvim-mini/mini.bracketed"),
	gh("nvim-mini/mini.pairs"),
	gh("nvim-mini/mini.surround"),
})
require("mini.ai").setup()
require("mini.bracketed").setup()
require("mini.pairs").setup()
require("mini.surround").setup()

vim.pack.add({ gh("ibhagwan/fzf-lua") })
require("fzf-lua").setup({ ui_select = {}, winopts = { border = "none", preview = { border = "none" } } })

vim.pack.add({ gh("stevearc/conform.nvim") })
require("conform").setup({
	formatters = { biome = { require_cwd = true } },
	formatters_by_ft = {
		css = { "prettier" },
		gleam = { "gleam" },
		go = { "goimports-reviser", "gofumpt" },
		html = { "prettier" },
		javascript = { "biome", "prettier", stop_after_first = true },
		javascriptreact = { "biome", "prettier", stop_after_first = true },
		json = { "biome", "prettier", stop_after_first = true },
		jsonc = { "biome", "prettier", stop_after_first = true },
		lua = { "stylua" },
		python = { "ruff_format", "ruff_organize_imports", "ruff_fix" },
		typescript = { "biome", "prettier", stop_after_first = true },
		typescriptreact = { "biome", "prettier", stop_after_first = true },
	},
	default_format_opts = { lsp_format = "fallback" },
	format_on_save = { timeout_ms = 1000 },
})

vim.pack.add({ gh("neovim/nvim-lspconfig") })
local servers = {
	"biome",
	"codebook",
	"cssls",
	"cssmodules_ls",
	"eslint",
	"gleam",
	"gopls",
	"html",
	"lua_ls",
	"ruff",
	"stylelint_lsp",
	"tsc",
	"ty",
}
vim.diagnostic.config({
	virtual_text = { current_line = true },
	severity_sort = true,
	float = { source = true },
})
vim.lsp.enable(servers)
local capabilities = blink.get_lsp_capabilities()
vim.lsp.config("*", { capabilities = capabilities })

wk.add({
	{ "g", group = "goto" },
	{ "gd", ":FzfLua lsp_definitions<cr>", desc = "definition" },
	{ "grr", ":FzfLua lsp_references<cr>", desc = "references" },
	{ "gri", ":FzfLua lsp_implementations<cr>", desc = "implementations" },
	{ "gra", ":FzfLua lsp_code_actions<cr>", desc = "code actions", mode = { "n", "x" } },
	{ "grd", ":FzfLua diagnostics_document<cr>", desc = "diagnostics" },

	{ "<leader>f", group = "find" },
	{ "<leader>ff", "<cmd>FzfLua files<cr>", desc = "files" },
	{ "<leader>fg", "<cmd>FzfLua live_grep<cr>", desc = "live grep" },
	{ "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "buffers" },
	{ "<leader>fr", "<cmd>FzfLua resume<cr>", desc = "resume" },
	{ "<leader>fw", "<cmd>FzfLua grep_cword<cr>", desc = "word under cursor" },

	{ "<leader>/", ":FzfLua grep_curbuf<cr>", desc = "current buffer" },

	{ "<leader>g", group = "git" },
	{ "<leader>gb", "<cmd>FzfLua git_blame<cr>", desc = "blame" },
	{ "<leader>gs", "<cmd>FzfLua git_status<cr>", desc = "status" },
	{ "<leader>gS", "<cmd>FzfLua git_stash<cr>", desc = "Stash" },

	{ "<leader>s", group = "search" },
	{ "<leader>sk", "<cmd>FzfLua keymaps<cr>", desc = "keymaps" },
	{ "<leader>sh", "<cmd>FzfLua helptags<cr>", desc = "help tags" },

	{ "<leader>h", group = "hunk" },
	{ "<leader>hs", gitsigns.stage_hunk, desc = "stage" },
	{ "<leader>hr", gitsigns.reset_hunk, desc = "reset" },
	{ "<leader>hp", gitsigns.preview_hunk, desc = "preview" },
	{ "<leader>hb", gitsigns.blame_line, desc = "blame" },
	{ "<leader>hd", gitsigns.duffthis, desc = "diff" },
})

wk.setup({ preset = "helix", win = { border = "none" } })

vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.hl.hl_op({ higroup = "IncSearch", timeout = 500 })
	end,
})

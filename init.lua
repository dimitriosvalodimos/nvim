local g, opt = vim.g, vim.opt

g.localmapleader = ","
g.mapleader = " "

opt.breakindent = true
opt.cmdheight = 0
opt.completeopt = { "menu", "menuone", "noselect", "fuzzy", "popup" }
opt.clipboard:append("unnamedplus")
opt.confirm = true
opt.copyindent = true
opt.cursorline = true
opt.diffopt:append("linematch:80")
opt.foldenable = false
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldmethod = "expr"
opt.grepformat = "%f:%l:%c:%m"
opt.grepprg = "rg --vimgrep --smart-case --hidden --glob '!node_modules' --glob '!.git' --glob '!dist' --glob '!build'"
opt.ignorecase = true
opt.inccommand = "split"
opt.infercase = true
opt.jumpoptions = "stack"
opt.laststatus = 3
opt.linebreak = true
opt.list = true
opt.listchars = {
	tab = "│ ",
	lead = "·",
	trail = "·",
	nbsp = "␣",
}
opt.matchpairs = "<:>,(:),{:},[:]"
opt.number = true
opt.preserveindent = true
opt.pumheight = 8
opt.relativenumber = true
opt.scrolloff = 8
opt.shiftround = true
opt.shiftwidth = 0
opt.showbreak = "↪ "
opt.sidescrolloff = 8
opt.signcolumn = "yes"
opt.smartcase = true
opt.smarttab = true
opt.smoothscroll = true
opt.softtabstop = -1
opt.spell = true
opt.spelllang = { "en_us", "de" }
opt.spelloptions = { "camel" }
opt.splitbelow = true
opt.splitkeep = "screen"
opt.splitright = true
opt.tabstop = 2
opt.termguicolors = true
opt.title = true
opt.undofile = true
opt.undolevels = 10000
opt.updatetime = 200
opt.wildignore:append({ "*/node_modules/*", "*/dist/*", "*/build/*", "*/target/*", "*/.git/*" })
opt.wildmode = "longest:full,full"
opt.wildoptions:append("fuzzy")
opt.wrap = false
opt.writebackup = false

require("vim._core.ui2").enable()
vim.cmd("packadd cfilter")
vim.cmd("packadd nohlsearch")
vim.cmd("packadd matchit")
vim.cmd("packadd nvim.difftool")

local gh = function(repo)
	return "https://github.com/" .. repo
end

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
	"markdown",
	"markdown_inline",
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
blink.setup({})

vim.pack.add({ gh("stevearc/oil.nvim") })
require("oil").setup({
	default_file_explorer = true,
	columns = {},
	view_options = {
		show_hidden = true,
	},
})
vim.keymap.set("n", "-", "<cmd>Oil<cr>")

vim.pack.add({ gh("lewis6991/gitsigns.nvim") })
require("gitsigns").setup({
	on_attach = function(bufnr)
		local gs = require("gitsigns")
		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, {
				buffer = bufnr,
				desc = desc,
			})
		end
		wk.add({
			{ "<leader>h", group = "hunk" },
			{ "<leader>hs", gs.stage_hunk, desc = "stage" },
			{ "<leader>hr", gs.reset_hunk, desc = "reset" },
			{ "<leader>hp", gs.preview_hunk, desc = "preview" },
			{ "<leader>hb", gs.blame_line, desc = "blame" },
			{ "<leader>hd", gs.duffthis, desc = "diff" },
		})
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
		lua = { "stylua" },
		gleam = { "gleam" },
		javascript = { "biome", "prettier", stop_after_first = true },
		javascriptreact = { "biome", "prettier", stop_after_first = true },
		typescript = { "biome", "prettier", stop_after_first = true },
		typescriptreact = { "biome", "prettier", stop_after_first = true },
		json = { "biome", "prettier", stop_after_first = true },
		jsonc = { "biome", "prettier", stop_after_first = true },
		css = { "prettier" },
		html = { "prettier" },
		markdown = { "prettier" },
	},
	default_format_opts = { lsp_format = "fallback" },
	format_on_save = { timeout_ms = 1000 },
})

vim.pack.add({ gh("neovim/nvim-lspconfig") })
local servers = {
	"biome",
	"codebook",
	"css_variables",
	"cssls",
	"cssmodules_ls",
	"eslint",
	"gleam",
	"html",
	"jsonls",
	"lua_ls",
	"sqls",
	"stylelint_lsp",
	"tsc",
}
vim.api.nvim_create_autocmd("LspAttach", {
	callback = function()
		wk.add({
			{ "g", group = "goto" },
			{ "gd", ":FzfLua lsp_definition<cr>", desc = "definition" },
			{ "grr", ":FzfLua lsp_references<cr>", desc = "references" },
			{ "gri", ":FzfLua lsp_implementations<cr>", desc = "implementations" },
			{ "gra", ":FzfLua lsp_code_actions<cr>", desc = "code actions", mode = { "n", "x" } },
			{ "grd", ":FzfLua diagnostics_document<cr>", desc = "diagnostics" },
		})
	end,
})
vim.diagnostic.config({
	virtual_text = { current_line = true },
	severity_sort = true,
	float = { source = true },
})
vim.lsp.enable(servers)
local capabilities = blink.get_lsp_capabilities()
vim.lsp.config("*", { capabilities = capabilities })

wk.add({
	{ "<leader>/", ":FzfLua grep_curbuf<cr>", desc = "current buffer" },

	{ "<Up>", "<Nop>", mode = { "i", "n" } },
	{ "<Down>", "<Nop>", mode = { "i", "n" } },
	{ "<Left>", "<Nop>", mode = { "i", "n" } },
	{ "<Right>", "<Nop>", mode = { "i", "n" } },

	{ "<leader>f", group = "find" },
	{ "<leader>ff", "<cmd>FzfLua files<cr>", desc = "files" },
	{ "<leader>fg", "<cmd>FzfLua live_grep<cr>", desc = "live grep" },
	{ "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "buffers" },
	{ "<leader>fr", "<cmd>FzfLua resume<cr>", desc = "resume" },
	{ "<leader>fw", "<cmd>FzfLua grep_cword<cr>", desc = "word under cursor" },

	{ "<leader>g", group = "git" },
	{ "<leader>gb", "<cmd>FzfLua git_blame<cr>", desc = "blame" },
	{ "<leader>gs", "<cmd>FzfLua git_status<cr>", desc = "status" },
	{ "<leader>gS", "<cmd>FzfLua git_stash<cr>", desc = "Stash" },

	{ "<leader>s", group = "search" },
	{ "<leader>sk", "<cmd>FzfLua keymaps<cr>", desc = "keymaps" },
	{ "<leader>sh", "<cmd>FzfLua helptags<cr>", desc = "help tags" },
})

wk.setup({ preset = "helix", win = { border = "none" } })

vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.hl.hl_op({ higroup = "IncSearch", timeout = 500 })
	end,
})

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
opt.pumborder = "single"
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
opt.winborder = "single"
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

vim.cmd("colorscheme retrobox")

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

---------------------
--- keymap helper ---
---------------------
vim.pack.add({ { src = gh("folke/which-key.nvim") } })
local wk = require("which-key")

--------------
--- syntax ---
--------------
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

------------------
--- completion ---
------------------
vim.pack.add({ { src = gh("Saghen/blink.cmp"), version = "v1.10.2" } })
local blink = require("blink.cmp")
blink.setup({

	completion = {
		menu = { border = "single" },
		documentation = { window = { border = "single" } },
	},
	signature = { window = { border = "single" } },
})

-----------
--- lsp ---
-----------
vim.pack.add({ { src = gh("neovim/nvim-lspconfig") } })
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
	callback = function(ev)
		vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = ev.buf })
	end,
})
vim.diagnostic.config({
	virtual_text = { current_line = true },
	severity_sort = true,
	float = { border = "single", source = true },
})
vim.lsp.enable(servers)
local capabilities = blink.get_lsp_capabilities()
vim.lsp.config("*", { capabilities = capabilities })
vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float)
vim.keymap.set("n", "<leader>x", vim.diagnostic.setloclist)
vim.keymap.set("i", "<C-Space>", vim.lsp.completion.get)
vim.keymap.set("n", "<leader>i", function()
	local enabled = vim.lsp.inlay_hint.is_enabled({
		bufnr = 0,
	})
	vim.lsp.inlay_hint.enable(not enabled, {
		bufnr = 0,
	})
end)

------------------
--- formatting ---
------------------
vim.pack.add({ { src = gh("stevearc/conform.nvim") } })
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

----------------
--- filetree ---
----------------
vim.pack.add({ { src = gh("stevearc/oil.nvim") } })
require("oil").setup({
	default_file_explorer = true,
	columns = {},
	view_options = {
		show_hidden = true,
	},
})
vim.keymap.set("n", "-", "<cmd>Oil<cr>")

-----------
--- git ---
-----------
vim.pack.add({ { src = gh("lewis6991/gitsigns.nvim") } })
require("gitsigns").setup({
	on_attach = function(bufnr)
		local gs = require("gitsigns")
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
		map("<leader>hs", gs.stage_hunk, "Stage hunk")
		map("<leader>hr", gs.reset_hunk, "Reset hunk")
		map("<leader>hp", gs.preview_hunk, "Preview hunk")
		map("<leader>hb", function()
			gs.blame_line({ full = true })
		end, "Blame line")
		map("<leader>hd", gs.diffthis, "Diff buffer")
	end,
})

-------------
--- utils ---
-------------
vim.keymap.set("x", "v", vim.fn.maparg("an", "x", false, true).callback)
vim.keymap.set("x", "V", vim.fn.maparg("in", "x", false, true).callback)
vim.pack.add({
	{ src = gh("nvim-mini/mini.ai") },
	{ src = gh("nvim-mini/mini.bracketed") },
	{ src = gh("nvim-mini/mini.pairs") },
	{ src = gh("nvim-mini/mini.surround") },
})
require("mini.ai").setup()
require("mini.bracketed").setup()
require("mini.pairs").setup()
require("mini.surround").setup()

--------------
--- finder ---
--------------
vim.pack.add({ { src = "https://github.com/ibhagwan/fzf-lua" } })
require("fzf-lua").setup({ ui_select = {} })
wk.add({
	{ "<leader>f", group = "[f]ind" },
	{ "<leader>ff", "<cmd>FzfLua files<cr>", desc = "[f]iles" },
	{ "<leader>fg", "<cmd>FzfLua live_grep<cr>", desc = "Live grep" },
	{ "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "Buffers" },
	{ "<leader>fr", "<cmd>FzfLua resume<cr>", desc = "Resume last picker" },
	{ "<leader>fq", "<cmd>FzfLua quickfix<cr>", desc = "Quickfix list" },
	{ "<leader>fw", "<cmd>FzfLua grep_cword<cr>", desc = "Grep word under cursor" },

	{ "<leader>g", group = "[g]it" },
	{ "<leader>gb", "<cmd>FzfLua git_blame<cr>", desc = "[b]lame" },
	{ "<leader>gs", "<cmd>FzfLua git_status<cr>", desc = "[s]tatus" },
	{ "<leader>gS", "<cmd>FzfLua git_stash<cr>", desc = "[S]tash" },

	{ "<leader>s", group = "[s]earch" },
	{ "<leader>sk", "<cmd>FzfLua keymaps<cr>", desc = "[k]eymaps" },
	{ "<leader>sh", "<cmd>FzfLua helptags<cr>", desc = "[h]elp tags" },
})
vim.keymap.set("n", "<leader>/", "<cmd>FzfLua grep_curbuf<cr>")

-----------------------
--- better quickfix ---
-----------------------
vim.pack.add({ { src = gh("kevinhwang91/nvim-bqf") } })
local ts = require("bqf.preview.treesitter")
ts.attach = function()
	return false
end
ts.tryAttach = function()
	return false
end
require("bqf").setup({ preview = { border = "single", winblend = 0 } })

--------------------------
--- general keymapping ---
--------------------------
vim.keymap.set({ "i", "n" }, "<Up>", "<Nop>")
vim.keymap.set({ "i", "n" }, "<Down>", "<Nop>")
vim.keymap.set({ "i", "n" }, "<Left>", "<Nop>")
vim.keymap.set({ "i", "n" }, "<Right>", "<Nop>")
vim.keymap.set("n", "<leader>q", "<cmd>copen<cr>")

wk.setup({ preset = "helix" })

vim.api.nvim_create_autocmd("TextYankPost", {
	callback = function()
		vim.hl.hl_op({ higroup = "IncSearch", timeout = 500 })
	end,
})

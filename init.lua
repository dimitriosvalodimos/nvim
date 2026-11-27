local g, opt = vim.g, vim.opt

g.localmapleader = ","
g.mapleader = " "
g.netrw_banner = 0

opt.autocomplete = true
opt.autoindent = true
opt.autoread = true
opt.backup = false
opt.clipboard = "unnamedplus"
opt.cmdheight = 0
opt.colorcolumn = "80"
opt.completeopt = { "fuzzy", "menu", "menuone", "noinsert", "popup", "preview" }
opt.confirm = true
opt.copyindent = true
opt.cursorline = true
opt.diffopt:append("linematch:60")
opt.foldenable = false
opt.grepprg = "rg --vimgrep --smart-case --hidden --glob '!node_modules' --glob '!.git' --glob '!dist' --glob '!build'"
opt.ignorecase = true
opt.incsearch = true
opt.infercase = true
opt.list = true
opt.matchpairs = "<:>,(:),{:},[:],=:;"
opt.number = true
opt.path:append("**")
opt.preserveindent = true
opt.pumborder = "single"
opt.pumheight = 8
opt.relativenumber = true
opt.scrolloff = 8
opt.shiftround = true
opt.shiftwidth = 0
opt.showmatch = true
opt.sidescrolloff = 8
opt.signcolumn = "yes"
opt.smartcase = true
opt.smartindent = true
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
opt.wildignore:append({"*/node_modules/*", "*/dist/*", "*/build/*", "*/target/*", "*/.git/*"})
opt.wildmenu = true
opt.wildmode = "longest:full,full"
opt.winborder = "single"
opt.wrap = false
opt.writebackup = false

require("vim._core.ui2").enable()
vim.cmd("packadd cfilter")
vim.cmd("packadd nohlsearch")
vim.cmd("packadd nvim.difftool")

vim.keymap.set({ "i", "n" }, "<Down>", "<Nop>")
vim.keymap.set({ "i", "n" }, "<Left>", "<Nop>")
vim.keymap.set({ "i", "n" }, "<Right>", "<Nop>")
vim.keymap.set({ "i", "n" }, "<Up>", "<Nop>")

vim.keymap.set('n', '-', '<Plug>(nvim-dir-up)')
-- vim.api.nvim_clear_autocmds({ group = 'nvim.snippet', buffer = 0 })
vim.keymap.set("n", "<leader>g", function()
    vim.cmd("silent grep! " .. vim.fn.input("Grep > "))
    vim.cmd("copen")
end)

vim.cmd("colorscheme catppuccin")

require("config.lsp")
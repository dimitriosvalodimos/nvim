vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("UserLspAttach", { clear = true }),
    callback = function(ev)
        vim.lsp.completion.enable(true, ev.data.client_id, ev.buf)
    end,
})

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true

vim.lsp.enable({
    "biome",
    "codebook",
    "css_variables",
    "cssls",
    "cssmodules_ls",
    "eslint",
    "html",
    "jsonls",
    "lua_ls",
    "sqls",
    "stylelint_lsp",
    "tsc"
})
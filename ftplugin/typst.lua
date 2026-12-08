vim.lsp.enable("tinymist")

if vim.g.typst_preview_loaded then
    return
end

vim.pack.add({
    {
        src = "https://github.com/chomosuke/typst-preview.nvim",
        version = vim.version.range("1.x"),
    },
})

require("typst-preview").setup({
    dependencies_bin = {
        tinymist = "tinymist",
        websocat = "websocat"
    },
})
vim.g.typst_preview_loaded = true

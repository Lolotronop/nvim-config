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
    invert_colors = "always",
    dependencies_bin = {
        tinymist = "tinymist",
        websocat = "websocat"
    },
})
vim.api.nvim_create_user_command("TypstPreviewToggleDark", function()
    if vim.bo.filetype ~= "typst" then
        vim.notify("Run this command from a Typst buffer", vim.log.levels.WARN)
        return
    end

    local config = require("typst-preview.config")
    local dark = config.opts.invert_colors ~= "always"
    config.opts.invert_colors = dark and "always" or "never"

    -- Tinymist reads the inversion setting at startup, so restart the current preview.
    local path = require("typst-preview.utils").get_buf_path(0)
    if path ~= "" then
        path = config.opts.get_main_file(path)
        local servers = require("typst-preview.servers")
        if servers.get(path) then
            local mode = servers.get_last_mode(path) or "document"
            vim.cmd.TypstPreviewStop()
            vim.cmd.TypstPreview({ args = { mode } })
        end
    end

    vim.notify("Typst preview dark mode " .. (dark and "on" or "off"))
end, { desc = "Toggle dark mode for Typst preview" })

vim.g.typst_preview_loaded = true

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

-- Ignore Super+Space if the Linux layout switch reaches terminal Neovim.
if vim.fn.has("linux") == 1 and not vim.g.neovide then
    vim.keymap.set("i", "<D-Space>", "<Nop>")
end

vim.o.scrolloff = 4

vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.opt.spell = true
vim.opt.spelllang = "ru_ru,en_us"
vim.opt.list = true
vim.opt.listchars = {
    tab = "  ",
    trail = "·",
    nbsp = "␣",
}

-- Preview substitutions live, as you type!
vim.opt.inccommand = "split"
vim.opt.cmdwinheight = 12
vim.opt.incsearch = true
vim.opt.cursorline = true
vim.opt.hlsearch = true
vim.opt.wrap = true

-- fix bun
vim.opt.backupcopy = "yes"

vim.diagnostic.config({
    severity_sort = true,
    virtual_lines = false,
    virtual_text = false,
    underline = false,
})

-- hide cmdline until you type
vim.opt.cmdheight = 0
-- optional: don't show partial commands in the corner
vim.opt.showcmd = false

vim.opt.swapfile = false
vim.opt.shada = { "'10", "<0", "s10", "h" }

vim.api.nvim_create_autocmd({ "DirChanged", "VimEnter" }, {
    group = vim.api.nvim_create_augroup("myconf_load_dirconf", { clear = true }),
    callback = function()
        local cwd_file = vim.fs.joinpath(vim.fn.getcwd(), "nvim.lua")
        if vim.fn.filereadable(cwd_file) == 1 then
            vim.cmd("luafile " .. vim.fn.fnameescape(cwd_file))
        end
    end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
    group = vim.api.nvim_create_augroup("myconf_jumplast", { clear = true }),
    callback = function()
        local mark = vim.api.nvim_buf_get_mark(0, '"')
        local lcount = vim.api.nvim_buf_line_count(0)
        if mark[1] > 0 and mark[1] <= lcount then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

require("vim._core.ui2").enable({
    enable = true, -- Whether to enable or disable the UI.
})

local function load_msvc()
    if vim.fn.has("win32") ~= 1 then
        return
    end

    local activate = [[D:\soft\msvc\setup_x64.bat]]

    local f = io.open(activate, "r")
    if not f then
        return
    end
    f:close()

    local handle = io.popen(string.format([[cmd /c ""%s" && set"]], activate))
    if not handle then
        return
    end

    for line in handle:lines() do
        local k, v = line:match("^([^=]+)=(.*)$")
        if k and v then
            vim.fn.setenv(k, v)
        end
    end

    handle:close()
end

load_msvc()

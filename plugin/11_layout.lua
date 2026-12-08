local en = [[`qwertyuiop[]asdfghjkl;'zxcvbnm,.~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>]]
local ru = [[ёйцукенгшщзхъфывапролджэячсмитьбюЁЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ]]
local special = [[;,\]]
vim.opt.langmap = vim.fn.escape(ru, special) .. ";" .. vim.fn.escape(en, special)

vim.pack.add({ "https://github.com/Wansmer/langmapper.nvim" })
require("langmapper").setup({
    default_layout = en,
    layouts = { ru = { layout = ru } },
    -- Translate both built-in Ctrl commands and mappings registered after setup.
    map_all_ctrl = true,
    hack_keymap = true,
})

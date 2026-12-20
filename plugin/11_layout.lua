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

local function map_ru_ctrl(mode, ru_key, en_key, rhs, opts)
    local lhs = "<C-" .. ru_key .. ">"
    vim.keymap.set(mode, lhs, rhs, opts)

    -- langmap can translate the key to an unsimplified lowercase Ctrl chord.
    -- Ordinary map syntax canonicalizes Ctrl chords, so use mapset for this form.
    local map = vim.fn.maparg(lhs, mode, false, true)
    map.lhsraw = map.lhsraw:sub(1, -#ru_key - 1) .. en_key
    vim.fn.mapset(map)
    vim.keymap.set(mode, lhs, rhs, opts)
end

local save = "<Cmd>silent! update | redraw<CR>"
map_ru_ctrl("n", "ы", "s", save, { silent = true, desc = "Save" })
map_ru_ctrl("i", "ы", "s", "<Esc>" .. save, { silent = true, desc = "Save and go to Normal mode" })
map_ru_ctrl("i", "ц", "w", "<C-w>", { desc = "Delete previous word" })

local up = { desc = "Centered half page up" }
local down = { desc = "Centered half page down" }
vim.keymap.set({ "n", "v" }, "<C-u>", "<C-u>zz", up)
vim.keymap.set({ "n", "v" }, "<C-d>", "<C-d>zz", down)
for _, mode in ipairs({ "n", "v" }) do
    map_ru_ctrl(mode, "г", "u", "<C-u>zz", up)
    map_ru_ctrl(mode, "в", "d", "<C-d>zz", down)
end

vim.o.timeoutlen = 66
vim.keymap.set("i", "jk", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "Jk", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "jK", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "JK", "<Esc>", { desc = "Faster exit" })

vim.keymap.set("i", "kj", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "Kj", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "kJ", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "KJ", "<Esc>", { desc = "Faster exit" })

vim.keymap.set("i", "ол", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "Ол", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "оЛ", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "ОЛ", "<Esc>", { desc = "Faster exit" })

vim.keymap.set("i", "ло", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "Ло", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "лО", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "ЛО", "<Esc>", { desc = "Faster exit" })

-- In Insert mode, langmap can translate the second key during map lookup.
vim.keymap.set("i", "оk", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "Оk", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "оK", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "ОK", "<Esc>", { desc = "Faster exit" })

vim.keymap.set("i", "лj", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "Лj", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "лJ", "<Esc>", { desc = "Faster exit" })
vim.keymap.set("i", "ЛJ", "<Esc>", { desc = "Faster exit" })

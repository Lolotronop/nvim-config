local prefix = "<C-b>"
local modes = { "n", "x", "s", "i", "t" }

-- Tabs
local function tab_create_map(key, rhs, desc)
    vim.keymap.set(modes, prefix .. "c" .. key, rhs, { desc = desc })
    vim.keymap.set({ "n", "x" }, "<leader>c" .. key, rhs, { desc = desc })
end

tab_create_map("c", function()
    vim.cmd.tabnew()
    require("mini.files").open()
end, "New tab: file explorer")

tab_create_map("f", function()
    vim.cmd.tabnew()
    require("fff").find_files()
end, "New tab: find files")

tab_create_map("t", function()
    local use_nu = vim.fn.has("win32") == 1 and vim.fn.executable("nu.exe") == 1
    vim.cmd.tabnew()
    vim.cmd.terminal(use_nu and "nu.exe" or "")
    vim.cmd.startinsert()
end, "New tab: terminal")

tab_create_map("g", function()
    vim.cmd.tabnew()
    require("fff").live_grep()
end, "New tab: live grep")

vim.keymap.set(modes, prefix .. "n", "<Cmd>tabnext<CR>", { desc = "Next tab" })
vim.keymap.set(modes, prefix .. "p", "<Cmd>tabprevious<CR>", { desc = "Previous tab" })

vim.keymap.set(modes, prefix .. "N", "<Cmd>silent! tabmove +1<CR>", { desc = "Move tab right" })
vim.keymap.set(modes, prefix .. "P", "<Cmd>silent! tabmove -1<CR>", { desc = "Move tab left" })

vim.keymap.set("n", "L", "<Cmd>tabnext<CR>", { desc = "Next tab" })
vim.keymap.set("n", "H", "<Cmd>tabprevious<CR>", { desc = "Previous tab" })

-- Splits
vim.keymap.set(modes, prefix .. "%", "<Cmd>rightbelow vsplit<CR>", { desc = "Split right" })
vim.keymap.set(modes, prefix .. '"', "<Cmd>rightbelow split<CR>", { desc = "Split below" })

vim.keymap.set(modes, prefix .. "h", "<Cmd>wincmd h<CR>", { desc = "Focus left split" })
vim.keymap.set(modes, prefix .. "j", "<Cmd>wincmd j<CR>", { desc = "Focus split below" })
vim.keymap.set(modes, prefix .. "k", "<Cmd>wincmd k<CR>", { desc = "Focus split above" })
vim.keymap.set(modes, prefix .. "l", "<Cmd>wincmd l<CR>", { desc = "Focus right split" })
vim.keymap.set(modes, prefix .. "<C-h>", "<Cmd>vertical resize -10<CR>", { desc = "Narrow split" })
vim.keymap.set(modes, prefix .. "<C-j>", "<Cmd>resize +10<CR>", { desc = "Make split taller" })
vim.keymap.set(modes, prefix .. "<C-k>", "<Cmd>resize -10<CR>", { desc = "Make split shorter" })
vim.keymap.set(modes, prefix .. "<C-l>", "<Cmd>vertical resize +10<CR>", { desc = "Widen split" })

vim.keymap.set({ "n", "x" }, prefix .. prefix, prefix, { desc = "Page up" })
vim.keymap.set({ "s", "i" }, prefix .. prefix, prefix, { desc = "Send Ctrl-B" })
vim.keymap.set("c", prefix .. prefix, prefix, { desc = "Go to start of command line" })
vim.keymap.set("t", prefix .. prefix, prefix, { desc = "Send Ctrl-B to terminal" })

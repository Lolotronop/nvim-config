vim.pack.add({
    "https://github.com/folke/snacks.nvim",
})

---@type snacks.Config
local opts = {
    bigfile = { enabled = true },
    indent = { enabled = true, char = "▏", animate = { enabled = false } },
    input = { enabled = true },
    notifier = { enabled = true, margin = { right = math.floor(vim.api.nvim_win_get_width(0)) - 9 } },
    quickfile = { enabled = true },
    statuscolumn = { enabled = true },
    terminal = {
        win = {
            wo = {
                winhighlight = table.concat({
                    "Normal:Normal",
                    "NormalNC:Normal",
                    "NormalFloat:Normal",
                    "WinBar:SnacksWinBar",
                    "WinBarNC:SnacksWinBarNC",
                    "FloatTitle:SnacksTitle",
                    "FloatFooter:SnacksFooter",
                    "WinSeparator:SnacksWinSeparator",
                }, ","),
                winblend = 0,
            },
        },
    },
    words = { enabled = true },
    picker = {
        enabled = true,
        layout = {
            layout = {       -- the layout itself
                width = 0.9, -- 0 is max
                height = 0.9,
            },
        },
    },
}

require("snacks").setup(opts)

vim.keymap.set("n", "<leader>nh", function()
    require("snacks").notifier.show_history()
end, { desc = "Nogification history" })

vim.keymap.set("n", "<leader>sh", Snacks.picker.help, { desc = "[S]earch [H]elp" })
vim.keymap.set("n", "<leader>sk", Snacks.picker.keymaps, { desc = "[S]earch [K]eymaps" })
vim.keymap.set("n", "<leader>sd", Snacks.picker.diagnostics_buffer, { desc = "[S]earch [D]iagnostics" })
vim.keymap.set("n", "<leader>sD", Snacks.picker.diagnostics, { desc = "[S]earch [D]iagnostics all" })
vim.keymap.set("n", "<leader>sr", Snacks.picker.resume, { desc = "[S]earch [R]esume" })

local function open_project(dir)
    local name = vim.fn.sha256(dir) .. ".vim"
    local path = vim.fs.joinpath(MiniSessions.config.directory, name)
    if vim.fs.normalize(vim.v.this_session) == path then
        return
    end
    if vim.fn.filereadable(path) == 1 then
        return MiniSessions.read(name)
    end

    -- First visit: save the outgoing layout before starting a clean session.
    if #vim.fn.getbufinfo({ bufmodified = 1, buflisted = 1 }) > 0 then
        return vim.notify("Save modified buffers before switching projects", vim.log.levels.WARN)
    end
    if vim.v.this_session ~= "" then
        MiniSessions.write()
    end
    vim.cmd("silent! %bwipeout!")
    vim.cmd.cd(vim.fn.fnameescape(dir))
    MiniSessions.write(name)
    vim.cmd("edit .")
end

vim.keymap.set("n", "<leader>sp", function()
    local dirs = {}

    local function add_dir(path)
        path = vim.fs.normalize(vim.fn.expand(path))
        if vim.fn.isdirectory(path) == 1 then
            table.insert(dirs, {
                text = path,
                file = path,
            })
        end
    end

    if vim.fn.has("win32") == 1 then
        for _, path in ipairs(vim.fn.globpath("D:/code", "*", false, true)) do
            add_dir(path)
        end
        add_dir("~/AppData/Local/nvim")
    else
        for _, path in ipairs(vim.fn.globpath("~/code", "*", false, true)) do
            add_dir(path)
        end
        add_dir("~/.config/nvim")
    end

    Snacks.picker.pick({
        source = "code_dirs",
        title = "Code dirs",
        items = dirs,
        format = "file",
        confirm = function(picker, item)
            picker:close()
            if item then
                vim.schedule(function() open_project(item.file) end)
            end
        end,
    })
end, { desc = "[S]earch [P]roject dirs" })

vim.keymap.set("n", "grr", Snacks.picker.lsp_references)
vim.keymap.set("n", "gd", Snacks.picker.lsp_definitions)
vim.keymap.set("n", "cs", Snacks.picker.spelling)

vim.keymap.set("n", "<leader>l", function()
    Snacks.lazygit.open()
end, { desc = "[L]azyGit" })

local function get_shell()
    if vim.fn.executable("fish") == 1 then
        return "fish"
    end

    if vim.fn.executable("nu.exe") == 1 then
        return "nu.exe"
    end

    return "fish"
end

local shell = get_shell()
local is_nu = shell == "nu.exe"
local sidebar_cmd = is_nu and { shell, "-e", "$env.config.shell_integration.osc133 = true" } or shell

---@type snacks.terminal.Opts
local termopts = {
    interactive = true,
    shell = shell,
    win = {
        position = "right",
        max_width = 70,
    },
}

-- Keep one session even when tabs have different working directories.
local sidebar
local has_command, pending
local function track_nu_prompt(buf)
    has_command, pending = false, nil
    vim.api.nvim_create_autocmd("TermRequest", {
        buffer = buf,
        callback = function(ev)
            local marker = ev.data.sequence:match("^\27%]133;([BCD])")
            if marker == "C" then
                has_command = true
            elseif pending and marker == "D" then
                -- Command finished (or Ctrl-C cleared the input line).
                pending.finished = true
            elseif pending and pending.finished and marker == "B" then
                -- Nushell has printed its next prompt and can accept input.
                pending = nil
                vim.api.nvim_chan_send(vim.bo[buf].channel, "\27[A\r")
            end
        end,
    })
end

local function focus_sidebar()
    if not sidebar or not sidebar:buf_valid() then
        sidebar = Snacks.terminal.open(sidebar_cmd, termopts)
        if is_nu then
            track_nu_prompt(sidebar.buf)
        end
    else
        sidebar:show():focus()
    end
end

vim.api.nvim_create_autocmd("TabEnter", {
    callback = function()
        if not sidebar or not sidebar:valid() or sidebar:on_current_tab() then
            return
        end
        -- Neovim cannot move the last non-floating window out of a tab.
        local tab = vim.api.nvim_win_get_tabpage(sidebar.win)
        if vim.fn.winlayout(vim.api.nvim_tabpage_get_number(tab))[1] == "leaf" then
            return
        end
        -- Move the existing split without taking focus from the destination tab.
        vim.api.nvim_win_set_config(sidebar.win, {
            split = "right",
            win = -1,
            width = vim.api.nvim_win_get_width(sidebar.win),
        })
    end,
})

vim.keymap.set("n", "<leader>th", function()
    if sidebar and sidebar:valid() then
        sidebar:hide()
    end
end, { desc = "[T]erminal [H]ide" })

vim.keymap.set("n", "<leader>tk", function()
    if sidebar and sidebar:buf_valid() then
        sidebar:close({ buf = true })
        sidebar = nil
    end
end, { desc = "[T]erminal [K]ill" })

vim.keymap.set("n", "<C-t>", function()
    if sidebar and sidebar:valid() and vim.api.nvim_get_current_buf() == sidebar.buf then
        sidebar:hide()
    else
        focus_sidebar()
    end
end, { desc = "Create/focus terminal" })

vim.keymap.set("t", "<C-t>", function()
    ---@diagnostic disable-next-line: param-type-mismatch
    pcall(vim.cmd, "wincmd h")
end, { desc = "Focus main window" })

vim.keymap.set("n", "<leader>tr", function()
    if not sidebar or not sidebar:buf_valid() or (is_nu and not has_command) then
        vim.notify("No command to rerun in the sidebar yet", vim.log.levels.INFO)
        return
    end
    if not sidebar:valid() then
        local editor = vim.api.nvim_get_current_win()
        sidebar:show()
        vim.api.nvim_set_current_win(editor)
    end
    local channel = vim.bo[sidebar.buf].channel
    if not is_nu then
        vim.api.nvim_chan_send(channel, "\27[A\r")
        return
    end
    if pending then
        return
    end
    local request = {}
    pending = request
    vim.api.nvim_chan_send(channel, "\3") -- interrupt or clear partial input
    vim.defer_fn(function()
        if pending == request then
            pending = nil
            vim.notify("Nushell did not return to a prompt; rerun cancelled", vim.log.levels.WARN)
        end
    end, 5000)
end, { desc = "[T]erminal [R]erun last command" })

---@type table<number, {token:lsp.ProgressToken, msg:string, done:boolean}[]>
local progress = vim.defaulttable()
vim.api.nvim_create_autocmd("LspProgress", {
    ---@param ev {data: {client_id: integer, params: lsp.ProgressParams}}
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        local value = ev.data.params
            .value --[[@as {percentage?: number, title?: string, message?: string, kind: "begin" | "report" | "end"}]]
        if not client or type(value) ~= "table" then
            return
        end
        local p = progress[client.id]

        for i = 1, #p + 1 do
            if i == #p + 1 or p[i].token == ev.data.params.token then
                p[i] = {
                    token = ev.data.params.token,
                    msg = ("[%3d%%] %s%s"):format(
                        value.kind == "end" and 100 or value.percentage or 100,
                        value.title or "",
                        value.message and (" **%s**"):format(value.message) or ""
                    ),
                    done = value.kind == "end",
                }
                break
            end
        end

        local msg = {} ---@type string[]
        progress[client.id] = vim.tbl_filter(function(v)
            return table.insert(msg, v.msg) or not v.done
        end, p)

        local spinner = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
        vim.notify(table.concat(msg, "\n"), "info", {
            id = "lsp_progress",
            title = client.name,
            opts = function(notif)
                notif.icon = #progress[client.id] == 0 and " "
                    or spinner[math.floor(vim.uv.hrtime() / (1e6 * 80)) % #spinner + 1]
            end,
        })
    end,
})

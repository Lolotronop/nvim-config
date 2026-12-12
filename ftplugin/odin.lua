vim.lsp.enable("ols")
require("custom/rad")

local quickfix_title = "Odin compiler errors"
local function odin_errors_to_quickfix(text)
    local items = {}

    -- Matches:
    -- D:/path/file.odin(13:18) Error: message
    local pattern = "^(.+)%((%d+):(%d+)%)%s+([^:]+):%s*(.+)$"

    for line in text:gmatch("[^\r\n]+") do
        local filename, lnum, col, severity, message = line:match(pattern)

        if filename then
            local type_map = {
                Error = "E",
                Warning = "W",
                Note = "I",
                Info = "I",
            }

            table.insert(items, {
                filename = filename,
                lnum = tonumber(lnum),
                col = tonumber(col),
                text = message,
                type = type_map[severity] or "E",
            })
        end
    end


    if #items > 0 then
        vim.fn.setqflist({}, "r", {
            title = quickfix_title,
            items = items,
        })

        local current_win = vim.api.nvim_get_current_win()

        vim.cmd("copen")

        if vim.api.nvim_win_is_valid(current_win) then
            vim.api.nvim_set_current_win(current_win)
        end
    end
end


function ODIN_build(cmd)
    local time = vim.loop.hrtime()

    ---@type vim.SystemCompleted
    local status = vim.async.await(3, vim.system, { vim.o.shell, vim.o.shellcmdflag, cmd }, { text = true })
    -- Process exit callbacks can run in a fast event; resume on the main loop.
    vim.async.await(vim.schedule)

    if string.len(status.stderr) > 0 then
        vim.notify("Build failed", vim.log.levels.ERROR)
        vim.schedule(function()
            odin_errors_to_quickfix(status.stderr)
        end)
        return false
    end

    -- clear the quickfix list on successful compile
    vim.schedule(function()
        local qf = vim.fn.getqflist({ title = 1 })
        if qf.title == quickfix_title then
            vim.fn.setqflist({}, "r")
            vim.cmd("cclose")
        end
    end)

    local elapsed = vim.loop.hrtime() - time

    vim.notify("Built in " .. elapsed / 1000000 .. " ms")
    return true
end

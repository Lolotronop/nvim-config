local api, async = vim.api, vim.async
local ns = api.nvim_create_namespace("rad")
local queue = async.semaphore(1)
-- Windows resolves bare `raddbg` to the .com wrapper, which loses piped IPC output.
local exe = vim.fn.executable("raddbg.exe") == 1 and "raddbg.exe" or "D:/soft/raddbg/raddbg.exe"
local breakpoints = {}

local function enqueue(fn)
    return async.run(function() return queue:with(fn) end)
end

local function ipc(command, arg, quiet)
    local ok, result = async.pawait(3, vim.system, { exe, "--ipc", command, arg }, { text = true, timeout = 2000 })
    async.await(vim.schedule)
    if ok and result.code == 0 then
        if result.stdout ~= "" then return result.stdout end
        if command ~= "eval" then return true end
    end
    if not quiet then
        vim.notify("RAD: " .. (ok and "no response, is the debugger open?" or tostring(result)), vim.log.levels.WARN)
    end
end

local function draw(buf)
    if not api.nvim_buf_is_loaded(buf) then return end
    api.nvim_buf_clear_namespace(buf, ns, 0, -1)
    local path = vim.fs.normalize(api.nvim_buf_get_name(buf)):lower()
    for _, bp in ipairs(breakpoints) do
        if bp.file and bp.file:lower() == path and bp.pos[1] > 0 and bp.pos[1] <= api.nvim_buf_line_count(buf) then
            api.nvim_buf_set_extmark(buf, ns, bp.pos[1] - 1, 0, {
                sign_text = bp.enabled and "●" or "○",
                sign_hl_group = bp.enabled and "RadBreakpoint" or "RadBreakpointDisabled",
                line_hl_group = bp.enabled and "RadBreakpointLine" or nil,
                priority = 100,
            })
        end
    end
end

-- RAD truncates each eval result at 512 characters. Batch indexed fields instead
-- of parsing the whole collection, and keep RAD's index independent of picker order.
local function refresh(quiet)
    local items, batch = {}, 8
    repeat
        local queries = {}
        for i = #items, #items + batch - 1 do
            local ref = ("query:breakpoints[%d]."):format(i)
            for _, field in ipairs({ "source_location", "address_location", "enabled" }) do
                table.insert(queries, ref .. field)
            end
        end
        local output = ipc("eval", table.concat(queries, "; eval "), quiet)
        if not output then return end
        local value = output:gmatch('value:%s*"([^\r\n]*)"')
        local done = false
        for _ = 1, batch do
            local source, address, enabled = value(), value(), value()
            if not enabled then return end
            if enabled == "" then
                done = true
                break
            end
            local file, line, col = source:match('\\"(.+):(%d+):(%d+)\\"')
            local location = file and (file .. ":" .. line) or address:gsub('\\"', '')
            table.insert(items, {
                index = #items,
                enabled = enabled == "true",
                file = file and vim.fs.normalize(file),
                pos = file and { tonumber(line), math.max(0, tonumber(col) - 1) },
                text = location,
                preview = file and "file" or { text = location },
            })
        end
    until done
    breakpoints = items
    for _, buf in ipairs(api.nvim_list_bufs()) do draw(buf) end
    return true
end

local function change(picker, item, command)
    if not item then return end
    enqueue(function()
        -- Indices shift on delete, including when a breakpoint was removed in RAD.
        if not refresh() then return end
        local current = breakpoints[item.index + 1]
        if not current or current.text ~= item.text then
            vim.notify("RAD: breakpoints changed, select again")
        elseif ipc(command, ("query:breakpoints[%d]"):format(item.index)) then
            refresh()
        end
        if #breakpoints == 0 then picker:close() else picker:find() end
    end)
end

local function pick()
    if not refresh() then return end
    if #breakpoints == 0 then return vim.notify("RAD: no breakpoints") end
    local keys = {
        ["<c-t>"] = { "rad_toggle", mode = { "n", "i" }, desc = "Enable/disable breakpoint" },
        ["<c-x>"] = { "rad_delete", mode = { "n", "i" }, desc = "Delete breakpoint" },
    }
    Snacks.picker.pick({
        title = "RAD Breakpoints  <C-t> enable/disable  <C-x> delete",
        finder = function() return breakpoints end,
        preview = "preview",
        format = function(item)
            local sign = item.enabled and { "● ", "RadBreakpoint" } or { "○ ", "RadBreakpointDisabled" }
            return { sign, { item.text } }
        end,
        confirm = function(picker, item)
            if item and item.file then picker:action("jump") end
        end,
        win = { input = { keys = keys }, list = { keys = keys } },
        actions = {
            rad_toggle = function(picker, item)
                if item then change(picker, item, item.enabled and "disable_breakpoint" or "enable_breakpoint") end
            end,
            rad_delete = function(picker, item) change(picker, item, "remove_breakpoint") end,
        },
    })
end

local M = {}

---Send a command to the running RAD instance. Await the task for stdout, true on silent success, or nil on failure.
---@param command string
---@param arg? string
function M.ipc(command, arg)
    return enqueue(function()
        local result = ipc(command, arg)
        if result and command:find("breakpoint", 1, true) then refresh() end
        return result
    end)
end

local function map(key, command, desc)
    vim.keymap.set("n", key, function()
        local location
        if command == "toggle_breakpoint" or command == "find_code_location" or command == "run_to_line" then
            local path = api.nvim_buf_get_name(0)
            -- RAD interprets semicolons as IPC command separators.
            if path == "" or path:find(";") then return end
            location = vim.fs.normalize(path) .. ":" .. vim.fn.line(".") .. ":1"
        end
        M.ipc(command, location)
    end, { desc = "[R]ad " .. desc })
end

map("<leader>rr", "run", "[r]un")
map("<leader>rk", "kill_all", "[k]ill all")
map("<leader>rdb", "clear_breakpoints", "[d]elete all [b]reakpoints")
map("<leader>ra", "toggle_breakpoint", "[a]dd/remove breakpoint")
map("<leader>rl", "find_code_location", "show current [l]ine")
map("<leader>rh", "run_to_line", "run [h]ere")
vim.keymap.set("n", "<leader>rb", function() enqueue(pick) end, { desc = "[R]ad [b]reakpoints" })

local function sync() enqueue(function() refresh(true) end) end
api.nvim_create_autocmd("BufReadPost", { callback = function(ev) draw(ev.buf) end })
api.nvim_create_autocmd("FocusGained", { callback = sync })
sync()

return M

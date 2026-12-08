vim.lsp.enable("tinymist")

if vim.fn.has("win32") == 1 then
    local function paste_image()
        local path = vim.api.nvim_buf_get_name(0)
        if path == "" or vim.bo.buftype ~= "" or not vim.bo.modifiable then
            vim.notify("Open a named, editable Typst buffer before pasting an image", vim.log.levels.WARN)
            return
        end

        local input = vim.fn.input({ prompt = "Image filename (blank for automatic): ", cancelreturn = false })
        if type(input) ~= "string" then
            return
        end

        local filename = vim.trim(input)
        if filename == "" then
            filename = ("%s%.0f.png"):format(os.date("image-%Y%m%d-%H%M%S-"), vim.uv.hrtime())
        else
            local stem = filename:gsub("%.[pP][nN][gG]$", "")
            local device = vim.trim(stem:match("^[^.]*")):upper()
            if stem == "" or stem:find('[%c<>:"/\\|?*]') or stem:match("[. ]$")
                or device == "CON" or device == "PRN" or device == "AUX" or device == "NUL"
                or device:match("^COM[0-9]$") or device:match("^LPT[0-9]$") then
                vim.notify("Enter a valid filename without a directory path", vim.log.levels.WARN)
                return
            end
            filename = stem .. ".png"
        end

        local relative_path = "img/" .. filename
        local destination = vim.fs.joinpath(vim.fs.dirname(path), relative_path)
        if vim.uv.fs_lstat(destination) then
            vim.notify(relative_path .. " already exists", vim.log.levels.WARN)
            return
        end
        local result = vim.system({ "powershell.exe", "-NoProfile", "-NonInteractive", "-STA", "-Command", [[
            $ErrorActionPreference = 'Stop'
            Add-Type -AssemblyName System.Windows.Forms
            Add-Type -AssemblyName System.Drawing
            $image = [System.Windows.Forms.Clipboard]::GetImage()
            if ($null -eq $image) { exit 3 }
            try {
                $path = $env:NVIM_TYPST_IMAGE_PATH
                [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
                $stream = [IO.File]::Open($path, [IO.FileMode]::CreateNew)
                try {
                    $image.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
                } finally {
                    $stream.Dispose()
                }
            } finally {
                $image.Dispose()
            }
        ]] }, { env = { NVIM_TYPST_IMAGE_PATH = destination }, text = true }):wait(10000)

        if result.code == 3 then
            vim.notify("Clipboard does not contain an image", vim.log.levels.WARN)
        elseif result.code ~= 0 then
            vim.notify("Could not save clipboard image: " .. vim.trim(result.stderr or ""), vim.log.levels.ERROR)
        else
            vim.api.nvim_put({ ('#image("%s")'):format(relative_path) }, "l", true, true)
        end
    end

    vim.api.nvim_buf_create_user_command(0, "TypstPasteImage", paste_image, { desc = "Paste clipboard image" })
    vim.keymap.set("n", "<leader>ip", paste_image, { buffer = true, desc = "Paste Typst image" })
end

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

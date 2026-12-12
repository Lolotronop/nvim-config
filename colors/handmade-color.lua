-- Casey's 2022 theme-casey.4coder palette.
-- https://github.com/4coder-community/4coder_themes/blob/686f2f50adafdedeab2974fba565791f60eb00eb/theme-casey.4coder
-- Base editor, plugin, and terminal highlights.
do
    local amount = tonumber(vim.g.handmade_lighten) or 0

    local function linearize(byte)
        local x = byte / 255
        return x <= 0.04045 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4
    end

    local function encode(x)
        x = math.max(0, math.min(1, x))
        local srgb = x <= 0.0031308 and 12.92 * x or 1.055 * x ^ (1 / 2.4) - 0.055
        return math.floor(255 * srgb + 0.5)
    end

    -- https://bottosson.github.io/posts/oklab/
    local function to_oklab(r, g, b)
        local l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
        local m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
        local s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
        return 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
            1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
            0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    end

    local function to_linear_rgb(L, a, b)
        local l = (L + 0.3963377774 * a + 0.2158037573 * b) ^ 3
        local m = (L - 0.1055613458 * a - 0.0638541728 * b) ^ 3
        local s = (L - 0.0894841775 * a - 1.2914855480 * b) ^ 3
        return 4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
            -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
            -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
    end

    local function in_gamut(r, g, b)
        return math.min(r, g, b) >= 0 and math.max(r, g, b) <= 1
    end

    local function lighten(hex)
        if amount <= 0 then return hex end

        local rgb = tonumber(hex:sub(2), 16)
        local L, a, b = to_oklab(
            linearize(math.floor(rgb / 65536)),
            linearize(math.floor(rgb / 256) % 256),
            linearize(rgb % 256)
        )
        L = math.min(1, L + amount)
        local r, g, blue = to_linear_rgb(L, a, b)
        if not in_gamut(r, g, blue) then
            -- Reduce chroma only as far as necessary, preserving lightness and hue.
            local lo, hi = 0, 1
            for _ = 1, 12 do
                local scale = (lo + hi) / 2
                if in_gamut(to_linear_rgb(L, a * scale, b * scale)) then
                    lo = scale
                else
                    hi = scale
                end
            end
            r, g, blue = to_linear_rgb(L, a * lo, b * lo)
        end
        return ("#%02X%02X%02X"):format(encode(r), encode(g), encode(blue))
    end

    local function hl(group, attrs)
        -- Lift foreground and underline colors, keeping the dark UI surfaces intact.
        if attrs.fg then attrs.fg = lighten(attrs.fg) end
        if attrs.sp then attrs.sp = lighten(attrs.sp) end
        vim.api.nvim_set_hl(0, group, attrs)
    end

    vim.opt.background = "dark"
    vim.cmd.highlight("clear")
    vim.g.colors_name = "handmade-color"

    -- Group swatches by color; comments retain the old palette keys.
    local c = {
        -- Black and gray
        black = "#000000",
        black_soft = "#0C0C0C",  -- bg (opaque)
        gray_dark = "#121212",   -- panel
        gray = "#686868",
        gray_bright = "#7F7F7F", -- comment

        -- Brown and tan
        brown_gray = "#302921",
        brown_darker = "#32271B",
        brown_dark = "#49341F",
        brown_muted = "#564B40", -- border
        brown = "#907553",
        tan = "#A08563",
        tan_bright = "#CDAA7D", -- fg
        tan_light = "#EAD8BC",

        -- Red and orange
        red_dark = "#321D1D",
        red = "#E64D4D",           -- delete
        red_light = "#E67D74",     -- modifier
        orange_dark = "#703419",   -- selection
        orange = "#CC5735",
        orange_bright = "#FFAD34", -- warning
        peach_dark = "#E0AD82",    -- macro (legacy, no active highlight)
        peach = "#DAB98F",

        -- Yellow and gold
        gold_darker = "#AC7B0B",  -- ochre
        gold_dark = "#B8860B",    -- keyword
        gold = "#D8A51D",
        yellow_light = "#E4D97D", -- info

        -- Green and teal
        green_dark = "#1A301A",
        green = "#33B333", -- add
        olive = "#6B8E23", -- string
        olive_light = "#91A94A",
        teal = "#478980",
        teal_muted = "#69998E",
        teal_light = "#91BDB1",

        -- Blue, purple, and pink
        blue_gray = "#87919D", -- doc
        blue = "#7495BA",
        blue_bright = "#87A6C9",
        blue_light = "#BFC9DB", -- field
        purple = "#AB7298",
        pink = "#D699B5",       -- number
    }

    local bg = c.black_soft
    if vim.g.handmade_color_transparent then
        -- Neovide blends black itself; terminals use their own default background.
        bg = vim.g.neovide and c.black or "NONE"
    end

    local ansi = {
        c.gray_dark, c.red, c.olive, c.gold_dark, c.blue, c.purple, c.teal_muted, c.tan_bright,
        c.gray_bright, c.red_light, c.olive_light, c.yellow_light, c.blue_bright, c.pink, c.teal_light, c.tan_light,
    }
    for i, color in ipairs(ansi) do
        vim.g["terminal_color_" .. (i - 1)] = i > 1 and lighten(color) or color
    end

    local groups = {
        Normal = { fg = c.tan, bg = bg },
        NormalFloat = { fg = c.tan_bright, bg = c.gray_dark },
        FloatBorder = { fg = c.brown_muted, bg = c.gray_dark },
        WinSeparator = { fg = c.brown_muted },
        CursorLine = { bg = c.gray_dark },
        LineNr = { fg = c.gray },
        CursorLineNr = { fg = c.gold_dark, bold = true },
        NonText = { fg = c.brown_muted },
        Visual = { fg = c.tan_bright, bg = c.orange_dark },
        CurSearch = { fg = c.tan_bright, bg = c.orange_dark, bold = true },
        MatchParen = { fg = c.yellow_light, bold = true, underline = true },
        Pmenu = { fg = c.tan_bright, bg = c.gray_dark },
        PmenuSbar = { bg = c.gray_dark },
        PmenuThumb = { bg = c.brown_muted },
        StatusLine = { fg = c.tan_bright, bg = c.gray_dark },
        StatusLineNC = { fg = c.gray_bright, bg = c.gray_dark },
        Folded = { fg = c.gray_bright, bg = c.gray_dark },
        LspInlayHint = { fg = c.gray_bright, italic = true },
        LspReferenceText = { bg = c.brown_darker },
        Comment = { fg = c.gray },
        Constant = { fg = c.olive },
        String = { fg = c.olive },
        Number = { fg = c.olive },
        Identifier = { fg = c.tan },
        Function = { fg = c.orange },
        Operator = { fg = c.brown },
        Delimiter = { fg = c.brown },
        Statement = { fg = c.gold_darker },
        Keyword = { fg = c.gold_darker },
        Type = { fg = c.gold },
        StorageClass = { fg = c.teal },
        PreProc = { fg = c.peach },
        Macro = { fg = c.teal },
        Special = { fg = c.peach },
        Underlined = { fg = c.blue_light, underline = true },
        Title = { fg = c.red_light, bold = true },
        Todo = { fg = c.peach },
        Directory = { fg = c.teal },
        HandmadeField = { fg = c.teal }, -- enum members; ordinary fields link to Identifier
        HandmadeDoc = { fg = c.gray },
        HandmadeBuiltinVariable = { fg = c.teal },
        HandmadePrimitive = { fg = c.gold_darker },
        DiagnosticError = { fg = c.red },
        DiagnosticWarn = { fg = c.gold_dark },
        DiagnosticInfo = { fg = c.yellow_light },
        DiagnosticHint = { fg = c.blue_gray },
        DiagnosticOk = { fg = c.green },
        RadBreakpoint = { fg = c.red },
        RadBreakpointDisabled = { fg = c.gray_bright },
        RadBreakpointLine = { bg = c.red_dark },
        DiffAdd = { bg = c.green_dark },
        DiffChange = { bg = c.brown_darker },
        DiffDelete = { fg = c.red, bg = c.red_dark },
        DiffText = { bg = c.brown_dark, bold = true },
        SnacksIndent = { fg = c.brown_gray },
        SnacksIndentScope = { fg = c.brown_muted },
        MiniDiffSignAdd = { fg = c.olive },
        MiniDiffSignDelete = { fg = c.red_light },
        MiniStatuslineModeNormal = { fg = c.gray_dark, bg = c.gold_dark, bold = true },
    }
    for group, attrs in pairs(groups) do hl(group, attrs) end

    -- Keep syntax, Tree-sitter, and LSP roles consistent without blanket LSP variable coloring.
    local links = {
        Normal = { "NormalNC" },
        NormalFloat = { "BlinkCmpMenu", "BlinkCmpDoc", "BlinkCmpSignatureHelp" },
        FloatBorder = { "BlinkCmpMenuBorder", "BlinkCmpDocBorder", "BlinkCmpSignatureHelpBorder" },
        Visual = { "VisualNOS", "Search", "PmenuSel", "BlinkCmpMenuSelection" },
        CurSearch = { "IncSearch" },
        StatusLine = { "MiniStatuslineFilename", "MiniStatuslineFileinfo", "MiniStatuslineDevinfo", "TabLineSel" },
        StatusLineNC = { "TabLine", "TabLineFill" },
        Comment = { "@comment", "@lsp.type.comment" },
        LspReferenceText = { "LspReferenceRead", "LspReferenceWrite" },
        HandmadeDoc = { "@comment.documentation", "@lsp.typemod.comment.documentation" },
        String = { "Character", "@string", "@character", "@lsp.type.string" },
        Number = { "Float", "@number", "@number.float", "@lsp.type.number" },
        Constant = { "Boolean", "@boolean", "@constant" },
        Identifier = { "@variable", "@variable.parameter", "@module", "@lsp.type.parameter", "@lsp.type.namespace",
            "@field", "@variable.member", "@property", "@lsp.type.property" },
        HandmadeField = { "@constant.enum", "@lsp.type.enumMember" },
        HandmadeBuiltinVariable = { "@variable.builtin", "@constant.builtin" },
        Function = { "@function", "@function.call", "@function.method", "@function.method.call",
            "@lsp.type.function", "@lsp.type.method" },
        HandmadePrimitive = { "@type.builtin" },
        Keyword = { "@keyword", "@lsp.type.keyword" },
        Type = { "@type", "@constructor", "@tag", "@lsp.type.type", "@lsp.type.class", "@lsp.type.enum",
            "@lsp.type.interface", "@lsp.type.struct", "@lsp.type.typeParameter" },
        StorageClass = { "@keyword.modifier", "@attribute", "@tag.attribute", "@lsp.type.decorator", "@lsp.type.modifier" },
        PreProc = { "@keyword.directive", "@keyword.import" },
        Macro = { "@function.macro", "@lsp.type.macro", "@function.builtin", "@lsp.typemod.function.defaultLibrary",
            "@lsp.typemod.method.defaultLibrary" },
        Operator = { "@operator", "@punctuation", "@tag.delimiter", "@lsp.type.operator" },
        Special = { "SpecialChar", "@string.escape", "@string.special" },
        Title = { "@markup.heading" },
        Underlined = { "@markup.link.url" },
        Todo = { "@comment.todo", "@comment.note" },
        DiagnosticOk = { "Added" },
        DiagnosticError = { "Error", "ErrorMsg", "@comment.error", "Removed" },
        DiagnosticWarn = { "WarningMsg", "@comment.warning", "Changed", "MiniDiffSignChange" },
        Directory = { "MiniFilesDirectory", "MiniIconsAzure", "MiniIconsBlue" }, -- Snacks already uses Directory.
    }
    for target, names in pairs(links) do
        for _, group in ipairs(names) do hl(group, { link = target }) end
    end

    for severity, color in pairs({
        Error = c.red, Warn = c.orange_bright, Info = c.yellow_light, Hint = c.blue_gray, Ok = c.green,
    }) do
        hl("DiagnosticUnderline" .. severity, { undercurl = true, sp = color })
    end
    for _, group in ipairs({ "SpellBad", "SpellCap", "SpellLocal", "SpellRare" }) do
        hl(group, { underline = true })
    end
end

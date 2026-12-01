-- Casey's 2022 theme-casey.4coder palette.
-- https://github.com/4coder-community/4coder_themes/blob/686f2f50adafdedeab2974fba565791f60eb00eb/theme-casey.4coder
-- Base editor, plugin, and terminal highlights.
do
    vim.opt.background = "dark"
    vim.cmd.highlight("clear")
    vim.g.colors_name = "handmade-color"

    local c = {
        bg = vim.g.handmade_color_transparent and "#000000" or "#0C0C0C",
        panel = "#121212",
        border = "#564B40",
        fg = "#CDAA7D",
        comment = "#7F7F7F",
        doc = "#87919D",
        blue = "#7495BA",
        blue_bright = "#87A6C9",
        keyword = "#B8860B",
        string = "#6B8E23",
        number = "#D699B5",
        field = "#BFC9DB",
        macro = "#E0AD82",
        modifier = "#E67D74",
        selection = "#703419",
        warning = "#FFAD34",
        info = "#E4D97D",
        add = "#33B333",
        delete = "#E64D4D",
    }
    local ansi = {
        c.panel, c.delete, c.string, c.keyword, c.blue, "#AB7298", "#69998E", c.fg,
        c.comment, c.modifier, "#91A94A", c.info, c.blue_bright, c.number, "#91BDB1", "#EAD8BC",
    }
    for i, color in ipairs(ansi) do
        vim.g["terminal_color_" .. (i - 1)] = color
    end

    local function hl(group, attrs) vim.api.nvim_set_hl(0, group, attrs) end

    local groups = {
        Normal = { fg = c.fg, bg = c.bg },
        NormalFloat = { fg = c.fg, bg = c.panel },
        FloatBorder = { fg = c.border, bg = c.panel },
        WinSeparator = { fg = c.border },
        CursorLine = { bg = c.panel },
        LineNr = { fg = c.comment },
        CursorLineNr = { fg = c.keyword, bold = true },
        NonText = { fg = c.border },
        Visual = { fg = c.fg, bg = c.selection },
        CurSearch = { fg = c.fg, bg = c.selection, bold = true },
        MatchParen = { fg = c.info, bold = true, underline = true },
        Pmenu = { fg = c.fg, bg = c.panel },
        PmenuSbar = { bg = c.panel },
        PmenuThumb = { bg = c.border },
        StatusLine = { fg = c.fg, bg = c.panel },
        StatusLineNC = { fg = c.comment, bg = c.panel },
        Folded = { fg = c.comment, bg = c.panel },
        LspInlayHint = { fg = c.comment, italic = true },
        LspReferenceText = { bg = "#32271B" },
        Comment = { fg = c.comment },
        Constant = { fg = c.string },
        String = { fg = c.string },
        Number = { fg = c.number },
        Identifier = { fg = c.fg },
        Function = { fg = c.fg },
        Operator = { fg = c.fg },
        Statement = { fg = c.keyword },
        Keyword = { fg = c.keyword },
        Type = { fg = c.keyword },
        StorageClass = { fg = c.modifier },
        PreProc = { fg = c.modifier },
        Macro = { fg = c.macro },
        Special = { fg = c.macro },
        Underlined = { fg = c.field, underline = true },
        Title = { fg = c.modifier, bold = true },
        Todo = { fg = c.macro, bold = true },
        HandmadeField = { fg = c.field },
        HandmadeDoc = { fg = c.doc },
        HandmadeBuiltinVariable = { fg = c.number },
        DiagnosticError = { fg = c.delete },
        DiagnosticWarn = { fg = c.warning },
        DiagnosticInfo = { fg = c.info },
        DiagnosticHint = { fg = c.doc },
        DiagnosticOk = { fg = c.add },
        DiffAdd = { bg = "#1A301A" },
        DiffChange = { bg = "#32271B" },
        DiffDelete = { fg = c.delete, bg = "#321D1D" },
        DiffText = { bg = "#49341F", bold = true },
        SnacksIndent = { fg = "#302921" },
        SnacksIndentScope = { fg = c.border },
        MiniDiffSignAdd = { fg = c.string },
        MiniDiffSignDelete = { fg = c.modifier },
        MiniFilesDirectory = { fg = c.blue_bright },
        MiniIconsAzure = { fg = c.blue_bright },
        MiniIconsBlue = { fg = c.blue_bright },
        MiniStatuslineModeNormal = { fg = c.panel, bg = c.keyword, bold = true },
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
        Function = { "@function", "@lsp.type.function", "@lsp.type.method" },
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
    }
    for target, names in pairs(links) do
        for _, group in ipairs(names) do hl(group, { link = target }) end
    end

    for severity, color in pairs({ Error = c.delete, Warn = c.warning, Info = c.info, Hint = c.doc, Ok = c.add }) do
        hl("DiagnosticUnderline" .. severity, { undercurl = true, sp = color })
    end
    for _, group in ipairs({ "SpellBad", "SpellCap", "SpellLocal", "SpellRare" }) do
        hl(group, { underline = true })
    end
end

-- Name swatches by color, then assign them to Neovim highlight roles below.
local c = {
    tan = "#A08563",
    gray = "#686868",
    ochre = "#AC7B0B",
    gold = "#D8A51D",
    orange = "#CC5735",
    teal = "#478980",
    olive = "#6B8E23",
    brown = "#907553",
    peach = "#DAB98F",
}

local function hl(name, attrs) vim.api.nvim_set_hl(0, name, attrs) end

for name, color in pairs({
    Identifier = c.tan,
    Comment = c.gray,
    HandmadeDoc = c.gray,
    Statement = c.ochre,
    Keyword = c.ochre,
    HandmadePrimitive = c.ochre,
    Type = c.gold,
    Function = c.orange,
    Macro = c.teal,
    StorageClass = c.teal,
    Directory = c.teal,
    HandmadeField = c.teal, -- enum members; ordinary fields link to Identifier
    HandmadeBuiltinVariable = c.teal,
    Constant = c.olive,
    String = c.olive,
    Number = c.olive,
    Operator = c.brown,
    Delimiter = c.brown,
    PreProc = c.peach,
    Special = c.peach,
    Todo = c.peach,
}) do
    hl(name, { fg = color })
end

-- Change plain text without changing the base theme's background or UI highlights.
local normal = vim.api.nvim_get_hl(0, { name = "Normal" })
normal.fg = c.tan
hl("Normal", normal)

-- Plugin groups use standard Neovim roles; Snacks already links folders to Directory.
for name, target in pairs({
    MiniFilesDirectory = "Directory",
    MiniIconsAzure = "Directory",
    MiniIconsBlue = "Directory",
    ["@function.call"] = "Function",
    ["@function.method"] = "Function",
    ["@function.method.call"] = "Function",
    ["@type.builtin"] = "HandmadePrimitive",
}) do
    hl(name, { link = target })
end

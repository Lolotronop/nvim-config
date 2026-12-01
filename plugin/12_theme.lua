vim.opt.termguicolors = true

if vim.g.neovide then
    vim.g.neovide_title_background_color = string.format(
        "%x",
        vim.api.nvim_get_hl(0, { id = vim.api.nvim_get_hl_id_by_name("Normal") }).bg
    )

    vim.o.guifont = "IosevkaTerm Nerd Font:h14"
    -- unfortunately, this does not actually fix anything if the glyphs are misaligned
    -- by more than ~half its height. so it is what it is with the padding top
    vim.g.neovide_fill_bottom_background = true
    -- TODO: figure out a way to do this across mathines
    vim.g.neovide_padding_top = 23
    vim.g.neovide_padding_bottom = 0
    vim.g.neovide_padding_right = 0
    vim.g.neovide_padding_left = 0
    vim.g.neovide_scroll_animation_length = 0.08
    vim.g.neovide_cursor_animation_length = 0.08
    vim.g.neovide_scroll_animation_far_lines = 1
    -- vim.g.neovide_cursor_trail_size = 1
    -- vim.g.neovide_cursor_short_animation_length = 0.04
end

local function apply_theme()
    if vim.g.neovide then
        local opacity = vim.g.handmade_color_transparent and 0.8 or 1.0
        vim.g.neovide_opacity = opacity
        vim.g.neovide_normal_opacity = opacity
    end
    vim.cmd.colorscheme("handmade-color")
end

-- Defaults to opaque. The toggle is session-local.
vim.api.nvim_create_user_command("HandmadeToggleBackground", function()
    vim.g.handmade_color_transparent = not vim.g.handmade_color_transparent
    apply_theme()
end, { desc = "Toggle Handmade between charcoal and black (80% opacity in Neovide)" })

apply_theme()

local M = {}

function M.setup(style, variant, utils)
    vim.o.winborder = "rounded"
    vim.opt.background = style
    require("modus-themes").setup({
        style = "auto",
        variants = "default",
        transparent = false,
        dim_inactive = false,
        hide_inactive_statusline = false,
        line_nr_column_background = false,
        sign_column_background = false,
        styles = { comments = { italic = false }, keywords = { italic = false }, functions = {}, variables = {} },
    })

    vim.cmd("colorscheme modus")

    vim.schedule(function()
        local c = {}

        c.bg = utils.get_color("Normal", "bg")
        c.fg = utils.get_color("Normal", "fg")
        c.func = utils.get_color("Function", "fg")
        c.string = utils.get_color("String", "fg")
        c.operator = utils.get_color("Operator", "fg")
        c.constant = utils.get_color("Constant", "fg")
        c.warning = utils.get_color("@comment.warning", "fg")
        c.number = utils.get_color("Number", "fg")
        c.boolean = utils.get_color("Boolean", "fg")

        if style == "dark" then
            c.alt = utils.color_changer.lighten(c.bg, 0.07)
            c.line = utils.color_changer.lighten(utils.get_color("CursorLine", "bg") or c.bg, 0.03)
            c.fg_unselected = utils.color_changer.darken(c.fg, 0.65)
            c.bg_unselected = utils.color_changer.lighten(c.bg, 0.07)
            c.fg_selected = c.fg
            c.bg_selected = c.bg_unselected
            c.bg_tabbar = c.bg_unselected
            c.fg_indicator = c.string
            c.fg_border = c.bg_tabbar
        elseif style == "light" then
            c.alt = utils.color_changer.darken(c.bg, 0.02)
            c.line = utils.color_changer.darken(utils.get_color("CursorLine", "bg") or c.bg, 0.08)
            c.fg_unselected = utils.color_changer.lighten(c.fg, 0.65)
            c.bg_unselected = utils.color_changer.darken(c.bg, 0.07)
            c.fg_selected = c.fg
            c.bg_selected = c.bg_unselected
            c.bg_tabbar = c.bg_unselected
            c.fg_indicator = c.string
            c.fg_border = c.bg_tabbar
        end

        utils.hl_overwrite({
            StatusLineTerm = { link = "StatusLine" },
            StatusLineTermNC = { link = "StatusLineNC" },
            SnacksImageMath = { fg = c.constant, bg = c.bg },
            SnacksPickerBorder = { fg = c.bg, bg = c.bg },
            SnacksPickerInput = { fg = c.fg, bg = c.alt },
            SnacksPickerNormal = { fg = c.fg, bg = c.alt },
            SnacksPickerMatch = { fg = c.string, bg = "none" },
            SnacksPickerInputBorder = { fg = c.alt, bg = c.alt },
            SnacksPickerBoxBorder = { fg = c.alt, bg = c.alt },
            SnacksPickerTitle = { fg = c.bg, bg = c.operator },
            SnacksPickerBoxTitle = { fg = c.bg, bg = c.string },
            SnacksPickerListCursorLine = { fg = "none", bg = c.line },
            SnacksPickerList = { bg = c.alt, fg = c.fg },
            SnacksPickerPrompt = { fg = c.func, bg = c.alt },
            SnacksPickerPreviewTitle = { fg = c.bg, bg = c.func },
            SnacksPickerPreview = { bg = c.bg },
            SnacksPickerToggle = { bg = c.func, fg = c.bg },
            SnacksPickerDir = { fg = c.operator },
            SnacksPickerSelected = { link = "Type" },
            WinSeparator = { fg = c.fg_unselected, bg = "none" },
            Directory = { bg = "none" },
            FloatBorder = { fg = c.fg, bg = "none" },
            LineNr = { bg = "none" },
            NormalFloat = { bg = "none" },
            BlinkCmpMenu = { link = "Normal" },
            BlinkCmpMenuBorder = { link = "Normal" },
            BlinkCmpLabelDetail = { link = "Type" },
            BlinkCmpSignatureHelpActiveParameter = { link = "Normal" },
            PmenuKind = { bg = "none" },
            PmenuExtra = { bg = "none" },
            CursorLine = { bg = c.line },
            TreesitterContext = { link = "Normal" },
            TreesitterContextSeparator = { fg = utils.color_changer.lighten(c.bg, 0.07), bg = "none" },
            TreesitterContextLineNumber = { bg = "none" },

            SignColumn = { bg = "none" },
            GitSignsAdd = { bg = "none" },
            GitSignsChange = { bg = "none" },
            GitSignsDelete = { bg = "none" },

            TabLineFill = { bg = c.bg_tabbar },
            TabLineSel = { bg = c.bg_selected, fg = c.fg_selected },
            TabLine = { bg = c.bg_unselected, fg = c.fg_unselected },
            TabLineIndicator = { bg = c.bg_tabbar, fg = c.fg_indicator },

            FloatingTabsActive = { fg = c.fg_selected, bg = c.bg_selected },
            FloatingTabsInactive = { fg = c.fg_unselected, bg = c.bg_unselected },
            FloatingTabsIndicator = { fg = c.fg_indicator, bg = c.bg_tabbar },
            FloatingTabsBorder = { fg = c.fg_border, bg = "NONE" },
            FloatingTabsSeparator = { fg = c.fg_indicator, bg = c.bg_tabbar },
        })
    end)
end

return M

local M = {}

function M.setup(style, variant, utils)
    vim.o.winborder = "rounded"
    vim.opt.background = style
    vim.cmd("colorscheme yugen")
    vim.schedule(function()
        c = require("yugen.palette")
        c.fg = utils.get_color("Normal", "fg")
        c.bg = utils.get_color("Normal", "bg")
        c.pickerBg = utils.color_changer.lighten(c.bg, 0.03)

        c.bg_unselected = utils.color_changer.lighten(c.bg, 0.05)
        c.fg_unselected = utils.color_changer.darken(c.fg, 0.45)
        c.fg_selected = c.fg
        c.bg_selected = c.bg_unselected
        c.bg_tabbar = c.bg_unselected
        c.fg_indicator = utils.get_color("Boolean", "fg")
        c.fg_border = c.bg_tabbar

        utils.hl_overwrite({
            SnacksImageMath = { fg = c.bg, bg = c.fg },
            SnacksPickerBorder = { fg = c.bg, bg = c.bg },
            SnacksPickerInput = { fg = c.fg, bg = c.pickerBg },
            SnacksPickerNormal = { fg = c.fg, bg = c.pickerBg },
            SnacksPickerMatch = { fg = utils.get_color("@comment.warning", "fg"), bg = "none" },
            SnacksPickerInputBorder = { fg = c.pickerBg, bg = c.pickerBg },
            SnacksPickerBoxBorder = { fg = c.pickerBg, bg = c.pickerBg },
            SnacksPickerTitle = { fg = c.bg, bg = c.string },
            SnacksPickerBoxTitle = { fg = c.bg, bg = c.plus },
            SnacksPickerListCursorLine = { fg = "none", bg = c.line },
            SnacksPickerList = { bg = c.pickerBg },
            SnacksPickerPrompt = { fg = c.func, bg = c.pickerBg },
            SnacksPickerPreviewTitle = { fg = c.bg, bg = c.func },
            SnacksPickerPreview = { bg = c.bg },
            SnacksPickerToggle = { bg = c.func, fg = c.bg },
            SnacksPickerDir = { fg = c.parameter },
            SnacksPickerSelected = { link = "Type" },
            -- StatusLine = { fg = "none", bg = c.bg_tabbar },
            Directory = { bg = "none" },
            -- StatusLineNC = { fg = "none", bg = c.bg_tabbar },
            Cursor = { fg = c.color200, bg = c.placeholder },
            CursorIM = { fg = c.color200, bg = c.placeholder },
            CursorColumn = { bg = c.color800 },
            CursorLine = { bg = c.color600 },
            CursorLineNr = { fg = c.color300 },
            NormalFloat = { bg = "none" },
            LineNr = { fg = c.floatBorder, bg = "none" },
            TreesitterContext = { link = "Normal" },
            TreesitterContextLineNumber = { link = "LineNr" },
            TreesitterContextSeparator = { link = "Comment" },
            BlinkCmpMenu = { link = "Normal" },
            BlinkCmpKind = { bg = "none" },
            BlinkCmpSource = { bg = "none" },
            PmenuExtra = { bg = "none" },
            -- RenderMarkdownCode = { bg = c.bg },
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

local M = {}

function M.setup(style, variant, utils)
    vim.o.winborder = "rounded"
    vim.opt.background = style

    require("rose-pine").setup({
        variant = variant,
        dark_variant = variant,
        dim_inactive_windows = false,
        extend_background_behind_borders = true,

        enable = {
            terminal = true,
            legacy_highlights = true,
            migrations = true,
        },

        styles = {
            bold = true,
            italic = true,
            transparency = false,
        },

        groups = {
            border = "muted",
            link = "iris",
            panel = "surface",

            error = "love",
            hint = "iris",
            info = "foam",
            note = "pine",
            todo = "rose",
            warn = "gold",

            git_add = "foam",
            git_change = "rose",
            git_delete = "love",
            git_dirty = "rose",
            git_ignore = "muted",
            git_merge = "iris",
            git_rename = "pine",
            git_stage = "iris",
            git_text = "rose",
            git_untracked = "subtle",

            h1 = "iris",
            h2 = "foam",
            h3 = "rose",
            h4 = "gold",
            h5 = "pine",
            h6 = "foam",
        },
    })

    vim.cmd("colorscheme rose-pine")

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

        if style == "dark" then
            c.alt = utils.color_changer.lighten(utils.get_color("Normal", "bg"), 0.015)
            c.line = utils.color_changer.lighten(utils.get_color("CursorLine", "bg"), 0.03)
            c.fg_unselected = utils.color_changer.darken(c.fg, 0.55)
            c.bg_unselected = utils.color_changer.darken(c.bg, 0.09)
            c.fg_selected = c.fg
            c.bg_selected = c.bg_unselected
            c.bg_tabbar = c.bg_unselected
            c.fg_indicator = c.string
            c.fg_border = c.bg_tabbar
            utils.hl_overwrite({
                -- StatusLineMain = { fg = utils.get_color("Normal", "fg"), italic = false },
                -- StatusLineSecondary = { fg = utils.color_changer.lighten(utils.get_color("Normal", "bg"), 0.40) },
            })
        elseif style == "light" then
            c.alt = utils.color_changer.darken(utils.get_color("Normal", "bg"), 0.05)
            c.line = utils.color_changer.darken(utils.get_color("CursorLine", "bg"), 0.08)
            c.fg_unselected = utils.color_changer.lighten(c.fg, 0.55)
            c.bg_unselected = utils.color_changer.darken(c.bg, 0.02)
            c.fg_selected = c.fg
            c.bg_selected = c.bg_unselected
            c.bg_tabbar = c.bg_unselected
            c.fg_indicator = c.string
            c.fg_border = c.bg_tabbar
            utils.hl_overwrite({
                -- StatusLineMain = { fg = utils.get_color("Normal", "fg"), italic = false },
                -- StatusLineSecondary = { fg = utils.color_changer.darken(utils.get_color("Normal", "bg"), 0.40) },
            })
        end
        utils.hl_overwrite({
            StatusLineTerm = { link = "StatusLine" },
            StatusLineTermNC = { link = "StatusLineNC" },
            SnacksImageMath = { fg = c.constant, bg = c.bg },
            SnacksPickerBorder = { fg = c.bg, bg = c.bg },
            SnacksPickerInput = { fg = c.fg, bg = c.alt },
            SnacksPickerNormal = { fg = c.fg, bg = c.alt },
            SnacksPickerMatch = { fg = c.warning, bg = "none" },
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
            BlinkCmpSignatureHelpActiveParameter = { link = "Normal" },
            CursorLine = { bg = c.line },
            TreesitterContext = { link = "Normal" },
            TreesitterContextSeparator = { fg = utils.color_changer.lighten(c.bg, 0.07), bg = "none" },
            TreesitterContextLineNumber = { bg = "none" },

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

local M = {}

M.sync_ghostty = function(style, c)
    local ghostty_path = vim.fn.expand("~/.config/ghostty/themes/current_theme.lua")
    local existing = {}
    local ok, mod = pcall(dofile, ghostty_path)
    if ok and type(mod) == "table" then
        existing = mod
    end

    existing[style] = c

    local theme_lines = { "local M = {}", "" }
    local styles = { "dark", "light" }
    for _, st in ipairs(styles) do
        if existing[st] then
            table.insert(theme_lines, "M." .. st .. " = {}")
            local order = {
                "background", "foreground", "cursor", "cursor_text",
                "selection_background", "selection_foreground",
            }
            for i = 0, 15 do
                table.insert(order, "color" .. i)
            end
            for _, k in ipairs(order) do
                local v = existing[st][k]
                if v and v ~= "" and v ~= "NONE" then
                    table.insert(theme_lines, string.format('M.%s.%s = "%s"', st, k, v))
                end
            end
            table.insert(theme_lines, "")
        end
    end
    table.insert(theme_lines, "return M\n")

    local f = io.open(ghostty_path, "w")
    if f then
        f:write(table.concat(theme_lines, "\n"))
        f:close()
    end
end

M.sync_yazi = function(c, get_color_fn)
    local hl = {
        tab_sel_bg    = get_color_fn("TabLineSel", "bg") or c.background,
        tab_sel_fg    = get_color_fn("TabLineSel", "fg") or c.foreground,
        tab_bg        = get_color_fn("TabLine", "bg") or c.background,
        tab_fg        = get_color_fn("TabLine", "fg") or c.color8,
        status_bg     = get_color_fn("StatusLine", "bg") or c.background,
        status_fg     = get_color_fn("StatusLine", "fg") or c.foreground,
        separator     = get_color_fn("WinSeparator", "fg") or c.color8,
        dir           = get_color_fn("Directory", "fg") or c.color4,
        msg_err       = get_color_fn("DiagnosticError", "fg") or c.color1,
        msg_warn      = get_color_fn("DiagnosticWarn", "fg") or c.color3,
        msg_info      = get_color_fn("DiagnosticInfo", "fg") or c.color6,
        git_add       = get_color_fn("DiffAdd", "fg") or c.color2,
        git_change    = get_color_fn("DiffChange", "fg") or c.color3,
    }

    local yazi_conf = {
        manager = {
            border_style = { fg = hl.separator },
            hovered      = { fg = hl.tab_sel_fg, bg = hl.tab_bg },
        },
        tabs = {
            active   = { fg = hl.tab_sel_fg, bg = hl.tab_sel_bg, bold = true },
            inactive = { fg = hl.tab_fg, bg = hl.tab_bg },
        },
        mode = {
            normal_main = { fg = c.background, bg = c.color4, bold = true },
            normal_alt  = { fg = c.foreground, bg = hl.tab_bg },
            select_main = { fg = c.background, bg = c.color2, bold = true },
            select_alt  = { fg = c.foreground, bg = hl.tab_bg },
            unset_main  = { fg = c.background, bg = c.color1, bold = true },
            unset_alt   = { fg = c.foreground, bg = hl.tab_bg },
        },
        status = {
            separator_background = hl.status_bg,
            separator_foreground = hl.status_fg,
            progress_label       = { fg = c.foreground, bg = hl.tab_bg, bold = true },
            progress_total       = { fg = c.color8, bg = hl.status_bg },
            permissions          = { fg = c.color2 },
        },
        input = {
            border   = { fg = hl.tab_sel_bg },
            title    = { fg = hl.tab_sel_fg },
            value    = { fg = c.foreground },
            selected = { bg = c.selection_background },
        },
        select = {
            border   = { fg = hl.tab_sel_bg },
            active   = { fg = c.color5, bold = true },
            inactive = { fg = c.foreground },
        },
        completion = {
            border   = { fg = hl.tab_sel_bg },
            active   = { fg = c.color6, bg = hl.tab_bg },
            inactive = { fg = c.foreground },
        },
        tasks = {
            border   = { fg = hl.tab_sel_bg },
            title    = { fg = hl.tab_sel_fg },
            hovered  = { fg = hl.tab_sel_fg, bg = hl.tab_bg },
        },
        which = {
            mask     = { bg = c.background },
            cand     = { fg = c.color6 },
            rest     = { fg = c.color8 },
            desc     = { fg = c.color5 },
        },
        notify = {
            title_info  = { fg = hl.msg_info },
            title_warn  = { hl.msg_warn },
            title_error = { hl.msg_err },
        },
        filetype = {
            rules = {
                { url = "*/", fg = hl.dir, bold = true },
            }
        }
    }

    local toml_output = { "# Auto-generated Yazi Theme via Structured Neovim highlights" }

    local function serialize_style(style_table)
        local props = {}
        if style_table.fg then table.insert(props, string.format('fg = "%s"', style_table.fg)) end
        if style_table.bg then table.insert(props, string.format('bg = "%s"', style_table.bg)) end
        if style_table.bold then table.insert(props, "bold = true") end
        return "{ " .. table.concat(props, ", ") .. " }"
    end

    for section, blocks in pairs(yazi_conf) do
        if section ~= "filetype" then
            table.insert(toml_output, string.format("\n[%s]", section))
            for key, val in pairs(blocks) do
                if type(val) == "table" then
                    table.insert(toml_output, string.format("%s = %s", key, serialize_style(val)))
                else
                    table.insert(toml_output, string.format('%s = "%s"', key, val))
                end
            end
        end
    end

    table.insert(toml_output, "\n[filetype]\nrules = [")
    for _, rule in ipairs(yazi_conf.filetype.rules) do
        local props = { string.format('url = "%s"', rule.url) }
        if rule.fg then table.insert(props, string.format('fg = "%s"', rule.fg)) end
        if rule.bold then table.insert(props, "bold = true") end
        table.insert(toml_output, "    { " .. table.concat(props, ", ") .. " },")
    end
    table.insert(toml_output, "]")

    local yazi_path = vim.fn.expand("~/.config/yazi/theme.toml")
    local yf = io.open(yazi_path, "w")
    if yf then
        yf:write(table.concat(toml_output, "\n") .. "\n")
        yf:close()
    end
end

M.sync_fish = function(style, c)
    local fish_path = vim.fn.expand("~/.config/fish/conf.d/theme.fish")
    local sel_bg = c.selection_background or c.color8 or "#444444"
    local search_bg = c.color4 or "#2fafff"

    local fish_lines = {
        "# Auto-generated Fish colors via Neovim theme sync",
        string.format('set -g fish_color_normal "%s"', c.foreground),
        string.format('set -g fish_color_command "%s"', c.color4),
        string.format('set -g fish_color_keyword "%s"', c.color5),
        string.format('set -g fish_color_quote "%s"', c.color2),
        string.format('set -g fish_color_redirection "%s"', c.color6),
        string.format('set -g fish_color_end "%s"', c.color2),
        string.format('set -g fish_color_error "%s"', c.color1),
        string.format('set -g fish_color_param "%s"', c.foreground),
        string.format('set -g fish_color_comment "%s"', c.color8),
        string.format('set -g fish_color_selection --background="%s"', sel_bg),
        string.format('set -g fish_color_search_match white --background="%s"', search_bg),
        string.format('set -g fish_color_operator "%s"', c.color6),
        string.format('set -g fish_color_escape "%s"', c.color6),
        string.format('set -g fish_color_autosuggestion "%s"', c.color8),
        string.format('set -g fish_color_cwd "%s"', c.color2),
        string.format('set -g fish_color_user "%s"', c.color2),
        "set -g fish_color_host normal",
        string.format('set -g fish_color_host_remote "%s"', c.color3),
        string.format('set -g fish_color_status "%s"', c.color1),
        "set -g fish_color_cancel --reverse",
        "",
    }

    local f = io.open(fish_path, "w")
    if f then
        f:write(table.concat(fish_lines, "\n"))
        f:close()
    end
end

return M

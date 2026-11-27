local M = {}

M.color_changer = {}
local WHITE = "#FFFFFF"
local BLACK = "#000000"

local function hexToRgb(color)
    if not color or type(color) ~= "string" then
        return { 0, 0, 0 }
    end
    local hex = "[abcdef0-9][abcdef0-9]"
    local pat = "^#?(" .. hex .. ")(" .. hex .. ")(" .. hex .. ")$"
    color = string.lower(color)

    local r, g, b = string.match(color, pat)
    if not r then
        return { 0, 0, 0 }
    end
    return { tonumber(r, 16), tonumber(g, 16), tonumber(b, 16) }
end

function M.color_changer.blend(a, coeff, b)
    local A = hexToRgb(a)
    local B = hexToRgb(b)
    local alpha = math.abs(coeff)

    local blendChannel = function(i)
        local ret = ((1 - alpha) * B[i] + alpha * A[i])
        return math.floor(math.min(math.max(0, ret), 255) + 0.5)
    end

    return string.format("#%02X%02X%02X", blendChannel(1), blendChannel(2), blendChannel(3))
end

function M.color_changer.lighten(a, coeff)
    return M.color_changer.blend(WHITE, coeff, a)
end

function M.color_changer.darken(a, coeff)
    return M.color_changer.blend(BLACK, coeff, a)
end

local function luminance(hex)
    local rgb = hexToRgb(hex)
    return (0.2126 * rgb[1] + 0.7152 * rgb[2] + 0.0722 * rgb[3]) / 255
end

local function contrast_ratio(hex1, hex2)
    local l1 = luminance(hex1)
    local l2 = luminance(hex2)
    if l1 < l2 then l1, l2 = l2, l1 end
    return (l1 + 0.05) / (l2 + 0.05)
end

local function is_grayscale(hex)
    local rgb = hexToRgb(hex)
    local max_diff = math.max(math.abs(rgb[1] - rgb[2]), math.abs(rgb[2] - rgb[3]), math.abs(rgb[1] - rgb[3]))
    return max_diff < 18
end

local function ensure_contrast(color, bg, min_ratio, is_light_theme)
    if not color or not bg then return color end
    if contrast_ratio(color, bg) >= min_ratio then
        return color
    end
    local target = is_light_theme and BLACK or WHITE
    local adjusted = color
    for step = 1, 10 do
        local factor = step * 0.1
        adjusted = M.color_changer.blend(target, factor, color)
        if contrast_ratio(adjusted, bg) >= min_ratio then
            return adjusted
        end
    end
    return adjusted
end

M.color_changer.luminance = luminance
M.color_changer.contrast_ratio = contrast_ratio
M.color_changer.is_grayscale = is_grayscale
M.color_changer.ensure_contrast = ensure_contrast

M.get_color = function(group, attr)
    local hl = vim.api.nvim_get_hl(0, { name = group, link = true })
    local color = hl[attr]
    if not color then
        return nil
    end
    return string.format("#%06x", color)
end

M.hl_overwrite = function(hls)
    for k, v in pairs(hls) do
        local hl = vim.api.nvim_get_hl(0, { name = k, link = false })
        for attr, color in pairs(v) do
            hl[attr] = color
        end
        vim.api.nvim_set_hl(0, k, hl)
    end
end

M.read_args = function(path)
    local file = io.open(path, "r")
    if not file then
        return {}
    end
    local args = {}
    for l in file:lines() do
        local content = {}
        for m in l:gmatch("([^=]+)=?") do
            table.insert(content, m)
        end
        if content[1] then
            args[content[1]] = content[2]
        end
    end
    file:close()
    return args
end

M.update_stylerc = function(theme, style, variant)
    local path = vim.fn.expand("~/.config/stylerc")
    local lines = {}
    local f = io.open(path, "r")
    if f then
        for line in f:lines() do
            if not line:match("^theme=") and not line:match("^style=") and not line:match("^variant=") then
                table.insert(lines, line)
            end
        end
        f:close()
    end
    table.insert(lines, "theme=" .. theme)
    table.insert(lines, "style=" .. style)
    table.insert(lines, "variant=" .. variant)
    local out = io.open(path, "w")
    if out then
        out:write(table.concat(lines, "\n") .. "\n")
        out:close()
    end
end

M.sync_system_theme = function()
    local style = vim.o.background
    local is_light = (style == "light")
    local bg = M.get_color("Normal", "bg")

    if not bg or bg == "" or bg == "NONE" then
        bg = M.get_color("BGIfNotTransparent", "bg")
        if not bg or bg == "" or bg == "NONE" then
            bg = is_light and "#FFFFFF" or "#000000"
        end
    end

    local fg = M.get_color("Normal", "fg")
    if not fg or fg == "" or fg == "NONE" then
        fg = is_light and "#000000" or "#FFFFFF"
    end

    local cursor = M.get_color("Cursor", "bg") or M.get_color("Cursor", "fg") or fg
    local cursor_text = bg
    local sel_bg = M.get_color("Visual", "bg")
    local sel_fg = M.get_color("Visual", "fg")

    -- Semantic fallback candidates for ANSI colors 1..6
    local semantic_fallbacks = {
        [1] = { -- Red
            groups = { "DiagnosticError", "ErrorMsg", "DiffDelete", "@diff.minus" },
            default = is_light and "#d32f2f" or "#e06c75",
        },
        [2] = { -- Green
            groups = { "DiagnosticOk", "DiffAdd", "@diff.plus", "String" },
            default = is_light and "#388e3c" or "#98c379",
        },
        [3] = { -- Yellow
            groups = { "DiagnosticWarn", "WarningMsg", "DiffChange", "@diff.delta", "Constant", "Number" },
            default = is_light and "#f57f17" or "#e5c07b",
        },
        [4] = { -- Blue
            groups = { "DiagnosticInfo", "DiagnosticHint", "Function", "Directory", "Keyword" },
            default = is_light and "#1976d2" or "#61afef",
        },
        [5] = { -- Magenta
            groups = { "DiagnosticHint", "Statement", "Keyword", "PreProc", "Special" },
            default = is_light and "#7b1fa2" or "#c678dd",
        },
        [6] = { -- Cyan
            groups = { "Type", "Operator", "SpecialChar", "Special" },
            default = is_light and "#0097a7" or "#56b6c2",
        },
    }

    local raw = {}
    for i = 0, 15 do
        raw[i] = vim.g["terminal_color_" .. i]
    end

    local c = {
        background = bg,
        foreground = fg,
        cursor = cursor,
        cursor_text = cursor_text,
        selection_background = sel_bg,
        selection_foreground = sel_fg,
    }

    -- 1. Base colors 1 to 6 (Red, Green, Yellow, Blue, Magenta, Cyan)
    for i = 1, 6 do
        local col = raw[i]
        if not col or col == "" or col == "NONE" or (is_grayscale(col) and i ~= 0 and i ~= 7) then
            for _, grp in ipairs(semantic_fallbacks[i].groups) do
                local candidate = M.get_color(grp, "fg")
                if candidate and candidate ~= "" and candidate ~= "NONE" and not is_grayscale(candidate) then
                    col = candidate
                    break
                end
            end
            col = col or semantic_fallbacks[i].default
        end
        c["color" .. i] = ensure_contrast(col, bg, 2.8, is_light)
    end

    -- 2. Detect & fix Black (0) and White (7)
    local col0 = raw[0]
    local col7 = raw[7]

    -- In standard ANSI: color 0 is Black (dark), color 7 is White (light)
    -- If theme inverted them (col0 is light and col7 is dark):
    if col0 and col7 and luminance(col0) > luminance(col7) then
        col0, col7 = col7, col0
    end

    if is_light then
        if not col0 or luminance(col0) > 0.35 then
            col0 = fg
            if luminance(col0) > 0.35 then col0 = "#1e1e1e" end
        end
        if not col7 or luminance(col7) < 0.65 then
            col7 = M.color_changer.blend(WHITE, 0.15, bg)
            if luminance(col7) < 0.65 then col7 = "#e5e5e5" end
        end
    else
        if not col0 or luminance(col0) > 0.25 then
            col0 = M.color_changer.blend(BLACK, 0.5, bg)
        end
        if not col7 or luminance(col7) < 0.55 then
            col7 = fg
            if luminance(col7) < 0.55 then col7 = "#dcd7ba" end
        end
    end

    c.color0 = col0
    c.color7 = col7

    local col8 = raw[8]
    local col15 = raw[15]

    if col8 and col15 and luminance(col8) > luminance(col15) then
        col8, col15 = col15, col8
    end

    if is_light then
        if not col8 or contrast_ratio(col8, bg) < 3.0 or luminance(col8) > 0.50 then
            local comment_col = M.get_color("Comment", "fg")
            if comment_col and contrast_ratio(comment_col, bg) >= 3.0 then
                col8 = comment_col
            else
                col8 = M.color_changer.blend(bg, 0.45, fg)
                if contrast_ratio(col8, bg) < 3.0 then col8 = "#606060" end
            end
        end
        if not col15 or luminance(col15) < 0.85 then
            col15 = WHITE
        end
    else
        if not col8 or contrast_ratio(col8, bg) < 2.5 or luminance(col8) < 0.15 then
            local comment_col = M.get_color("Comment", "fg")
            if comment_col and contrast_ratio(comment_col, bg) >= 2.5 then
                col8 = comment_col
            else
                col8 = M.color_changer.blend(bg, 0.45, fg)
                if contrast_ratio(col8, bg) < 2.5 then col8 = "#707070" end
            end
        end
        if not col15 or luminance(col15) < luminance(col7) or luminance(col15) < 0.70 then
            col15 = M.color_changer.blend(WHITE, 0.3, col7)
            if luminance(col15) < 0.80 then col15 = WHITE end
        end
    end

    c.color8 = col8
    c.color15 = col15

    for i = 1, 6 do
        local bright_idx = i + 8
        local col = raw[bright_idx]
        local base_col = c["color" .. i]

        if not col or col == "" or col == "NONE" or col == raw[i] or (is_grayscale(col) and not is_grayscale(base_col)) then
            if is_light then
                col = M.color_changer.blend(BLACK, 0.08, base_col)
            else
                col = M.color_changer.blend(WHITE, 0.20, base_col)
            end
        end
        c["color" .. bright_idx] = ensure_contrast(col, bg, 2.8, is_light)
    end

    for i = 0, 15 do
        vim.g["terminal_color_" .. i] = c["color" .. i]
    end

    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "terminal" then
            for i = 0, 15 do
                vim.b[buf]["terminal_color_" .. i] = c["color" .. i]
            end
        end
    end

    local sync_tools = require("utils.system_theme_sync")
    sync_tools.sync_ghostty(style, c)
    sync_tools.sync_yazi(c, M.get_color)
    sync_tools.sync_fish(style, c)

    local config_script = vim.fn.expand("~/.config/ghostty/config.lua")
    if vim.fn.filereadable(config_script) == 1 then
        os.execute("lua " .. config_script .. " >/dev/null 2>&1")
    end
end

M.load_theme = function()
    for i = 0, 15 do
        vim.g["terminal_color_" .. i] = nil
    end

    local stylerc_path = os.getenv("HOME") .. "/.config/stylerc"
    local args = M.read_args(stylerc_path)
    local theme_name = args.theme
    if not theme_name then
        return
    end

    package.loaded["themes." .. theme_name] = nil

    local ok, theme_module = pcall(require, "themes." .. theme_name)
    if ok then
        vim.cmd("highlight clear")
        if vim.fn.exists("syntax_on") then
            vim.cmd("syntax reset")
        end

        theme_module.setup(args.style, args.variant, M)
        vim.api.nvim_exec_autocmds("ColorScheme", { modeline = false })
        vim.opt.termguicolors = true
        require("themes.generic_style").apply()
        M.sync_system_theme()

        vim.schedule(function()
            local cursor_color = M.get_color("Cursor", "bg") or M.get_color("Normal", "fg")
            if cursor_color and cursor_color:match("^#") then
                -- Send OSC 12 (Change Cursor Color) escape code
                -- \27]12; sets the cursor color, \27\\ terminates the string sequence cleanly
                io.write(string.format("\27]12;%s\27\\", cursor_color))
                io.flush()
            end
        end)
    else
        vim.notify("Theme Refresh Failed: " .. theme_name, vim.log.levels.ERROR)
    end
end

vim.api.nvim_create_user_command("SyncTheme", function()
    M.sync_system_theme()
    local ok, theme_sync = pcall(require, "utils.theme_ssh_sync")
    if ok and theme_sync.sync then
        theme_sync.sync()
    end
    vim.notify("Terminal and system theme synced!", vim.log.levels.INFO)
end, { desc = "Sync current Neovim theme to Ghostty, Yazi, and SSH targets" })

vim.api.nvim_create_autocmd("TermOpen", {
    desc = "Ensure terminal buffer inherits sanitized ANSI palette",
    callback = function(args)
        for i = 0, 15 do
            local col = vim.g["terminal_color_" .. i]
            if col then
                vim.b[args.buf]["terminal_color_" .. i] = col
            end
        end
    end,
})

return M

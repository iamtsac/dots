-- highlighter.lua

local M = {}

M.colors = {
    dark = "#3D0759",
    light = "#fcf151",
}

local function parse_winhighlight(wh)
    local map = {}
    if wh == nil or wh == "" then
        return map
    end
    for pair in wh:gmatch("[^,]+") do
        local from, to = pair:match("^(.-):(.*)$")
        if from and to and from ~= "" then
            map[from] = to
        end
    end
    return map
end

local function serialize_winhighlight(map)
    local parts = {}
    for from, to in pairs(map) do
        table.insert(parts, from .. ":" .. to)
    end
    table.sort(parts)
    return table.concat(parts, ",")
end

-- Set (or remove) a single From:To entry in the CURRENT window's
local function set_winhl_entry(from_group, to_group)
    local current = parse_winhighlight(vim.wo.winhighlight)
    if to_group == nil then
        current[from_group] = nil
    else
        current[from_group] = to_group
    end
    vim.wo.winhighlight = serialize_winhighlight(current)
end

local function define_highlighter_colors()
    local color = (vim.o.background == "light") and M.colors.light or M.colors.dark
    vim.api.nvim_set_hl(0, "HighlighterCursorLine", { bg = color })
end

function M.setup()
    vim.g.highlighter_on = false
    define_highlighter_colors()

    vim.api.nvim_create_augroup("Highlighter", { clear = true })

    -- Keep the custom highlight color correct across theme/background changes.
    vim.api.nvim_create_autocmd("ColorScheme", {
        group = "Highlighter",
        callback = define_highlighter_colors,
    })

    vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
        group = "Highlighter",
        pattern = { "*" },
        callback = function()
            if vim.g.highlighter_on then
                vim.wo.cursorline = true
                set_winhl_entry("CursorLine", "HighlighterCursorLine")
            end
        end,
    })

    vim.api.nvim_create_autocmd({ "BufLeave", "WinLeave" }, {
        group = "Highlighter",
        pattern = { "*" },
        callback = function()
            vim.wo.cursorline = false
            set_winhl_entry("CursorLine", nil) -- remove only our entry, keep the rest
        end,
    })
end

function M.toggle()
    vim.g.highlighter_on = not vim.g.highlighter_on
    if vim.g.highlighter_on then
        vim.wo.cursorline = true
        set_winhl_entry("CursorLine", "HighlighterCursorLine")
    else
        vim.wo.cursorline = false
        set_winhl_entry("CursorLine", nil)
    end
    vim.notify("[highlighter] " .. (vim.g.highlighter_on and "on" or "off"))
end

vim.api.nvim_create_user_command("HighlighterToggle", function()
    M.toggle()
end, { desc = "Toggle lecture-mode cursorline highlighter" })

return M

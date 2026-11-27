require("utils.floating_tabbar").setup({
    position = {row = 0, col = 0.5},
    margin = { top = 0, side = 0 },
    style = {
        bar_prefix = "",
        bar_postfix = "",
        tab_prefix = " ",
        tab_postfix = " ",
        selected_indicator = "● ",
        unselected_indicator = "○ ",
        separator = " ",
        active_hl = "FloatingTabsActive",
        inactive_hl = "FloatingTabsInactive",
        border_hl = "FloatingTabsBorder",
        indicator_hl = "FloatingTabsIndicator",
        separator_hl = "FloatingTabsSeparator",
    },
    auto_hide = {
        cursor_overlap = false,
        text_overlap = false,
    },
})

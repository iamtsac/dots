local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable", -- latest stable release
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    { "folke/which-key.nvim", dependencies = { "echasnovski/mini.icons", version = false } },
    { "nvim-treesitter/nvim-treesitter", version = false, build = ":TSUpdate", branch = "main" },
    { "nvim-treesitter/nvim-treesitter-context", dependencies = { "nvim-treesitter/nvim-treesitter" } },
    {
        "nvim-treesitter/nvim-treesitter-textobjects",
        branch = "main",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
    },
    { "folke/snacks.nvim", priority = 1000, lazy = false },
    { "nvim-tree/nvim-web-devicons" },
    -- { "lewis6991/gitsigns.nvim" },
    -- Git Plugins
    { "esmuellert/codediff.nvim" },
    {
        "echasnovski/mini.diff",
        version = "*", -- Tracks stable releases
        event = { "BufReadPost", "BufNewFile" }, -- Load only when a file buffer is opened
    },
    {
        "NeogitOrg/neogit",
        lazy = true,
        cmd = "Neogit",
    },

    { "numToStr/Comment.nvim" },
    { "stevearc/conform.nvim" },
    { "tiagovla/scope.nvim", config = true },
    { "williamboman/mason.nvim" },
    { "neovim/nvim-lspconfig" },
    { "stevearc/oil.nvim", dependencies = { "nvim-tree/nvim-web-devicons" } },
    {
        "OXY2DEV/markview.nvim",
        lazy = true,
    },
    {
        "Saghen/blink.cmp",
        version = "v1.*",
        dependencies = { "rafamadriz/friendly-snippets" },
        build = "cargo build --release",
    },
    {
        "catgoose/nvim-colorizer.lua",
        lazy = true, -- don't load at startup
        cmd = { "ColorizerAttachToBuffer", "ColorizerToggle" }, -- load when these commands are used
        opts = function()
            require("colorizer").setup()
        end,
    },
    { "stevearc/overseer.nvim" },
    { "webhooked/kanso.nvim", lazy = true, priority = 1000 },
    { "miikanissi/modus-themes.nvim", priority = 1000 },
    { "Mofiqul/vscode.nvim", lazy = true, priority = 1000 },
    { "vague-theme/vague.nvim", lazy = true, priority = 1000 },
    { "dgox16/oldworld.nvim", lazy = true, priority = 1000 },
    { "metalelf0/black-metal-theme-neovim", lazy = true, priority = 1000 },
    { "oskarnurm/koda.nvim", lazy = true, priority = 1000 },
    { "casedami/neomodern.nvim", lazy = true, priority = 1000 },
    { "savq/melange-nvim", lazy = true, priority = 1000 },
    { "bettervim/yugen.nvim", lazy = true, priority = 1000 },
    { "rose-pine/neovim", name = "rose-pine", lazy = true, priority = 1000 },
    { "rebelot/kanagawa.nvim", lazy = true, priority = 1000 },
    -- { "ajbucci/ipynb.nvim", lazy = true },
})

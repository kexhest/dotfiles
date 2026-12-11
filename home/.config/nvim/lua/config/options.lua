vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.mouse = "a"
opt.showmode = false -- lualine shows the mode
opt.laststatus = 3
opt.splitright = true
opt.splitbelow = true
opt.confirm = true

opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.smartindent = true

opt.ignorecase = true
opt.smartcase = true

opt.undofile = true
opt.updatetime = 250
opt.timeoutlen = 300

-- Over SSH, leave yanks to the remote clipboard alone; locally share the system clipboard.
opt.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus"

-- No blank/help/terminal/tabpages: special windows (explorer, trouble, picker, lazygit) never come
-- back with a session, nor do the empty tab pages they would leave.
opt.sessionoptions = { "buffers", "curdir", "folds", "winsize" }

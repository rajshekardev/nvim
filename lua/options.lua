
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- Completion
vim.opt.wildmenu = true
vim.opt.wildoptions = "pum,fuzzy"
vim.opt.wildmode = "full"
vim.opt.completeopt = "menuone,noselect"
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- File search
vim.opt.path = ".,,**"

-- hot reload file changes
vim.opt.autoread = true

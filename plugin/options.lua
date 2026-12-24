-- ui
  vim.opt.laststatus = 3
vim.opt.cmdheight = 0

-- Completion
vim.opt.wildmenu = true
vim.opt.wildoptions = "pum,fuzzy"
vim.opt.wildmode = "full"
vim.opt.completeopt = "menuone,noselect"
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Edit formatting
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true

vim.opt.signcolumn = "yes"
vim.opt.undofile = true

-- Line numbers
vim.opt.number = true
vim.opt.relativenumber = true

-- File search
vim.opt.path = ".,,**"

-- hot reload file changes
vim.opt.autoread = true

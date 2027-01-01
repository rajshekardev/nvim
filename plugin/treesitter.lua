vim.pack.add({
  {
    src = "https://github.com/nvim-treesitter/nvim-treesitter",
  },
})

local ts = require("nvim-treesitter")

-- Blood is not in nvim-treesitter's built-in parser list yet. Register its
-- parser source on TSUpdate, which nvim-treesitter fires before installing.
-- Queries live in <config>/queries/blood and are loaded via runtimepath, so
-- they travel with this config and need no symlinks or OS-specific paths.
vim.filetype.add({
  extension = {
    blood = "blood",
  },
})

vim.api.nvim_create_autocmd("User", {
  pattern = "TSUpdate",
  callback = function()
    require("nvim-treesitter.parsers").blood = {
      install_info = {
        url = "https://github.com/anomalyco/tree-sitter-blood",
        branch = "main",
      },
    }
  end,
})

ts.setup({
  install_dir = vim.fs.joinpath(vim.fn.stdpath("data"), "site"),
})

local languages = {
  "odin",
  "lua",
  "vim",
  "vimdoc",
  "bash",
  "blood",
  "python",
  "javascript",
  "typescript",
  "tsx",
  "html",
  "css",
  "json",
  "yaml",
  "toml",
  "markdown",
  "markdown_inline",
  "c",
  "cpp",
  "rust",
  "go",
  "gomod",
  "gosum",
  "sql",
  "regex",
  "diff",
  "query",
  "printf",
  "blood",
}

ts.install(languages, { max_jobs = 4 })

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    local ok = pcall(vim.treesitter.start, args.buf)
    if not ok then return end

    vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.wo.foldmethod = "expr"
    vim.wo.foldenable = false
    vim.opt.foldlevel = 99
  end,
})

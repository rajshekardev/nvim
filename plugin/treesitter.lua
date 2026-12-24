vim.pack.add({
  {
    src = "https://github.com/nvim-treesitter/nvim-treesitter",
  },
})

local ts = require("nvim-treesitter")

ts.setup({
  install_dir = vim.fn.stdpath("data") .. "/site",
})

local languages = {
  "odin",
  "lua",
  "vim",
  "vimdoc",
  "bash",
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
}

ts.install(languages)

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

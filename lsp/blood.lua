-- nvim/lsp/blood.lua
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
      },
    }
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "blood",
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
    vim.wo[0][0].foldmethod = "expr"
    vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.wo[0][0].foldlevel = 99
  end,
})

---@type vim.lsp.Config
return {
  cmd = { "blood", "lsp" },
  filetypes = { "blood" },
  root_markers = {
    "workspace.blood",
    "package.blood",
    ".git",
  },
}

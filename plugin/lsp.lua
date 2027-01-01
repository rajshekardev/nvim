vim.lsp.enable({
  "lua_ls",
  "ols",
  "rust_analyzer",
  "blood"
})

vim.keymap.set("n", "<leader>cf", function() vim.lsp.buf.format({ async = false, timeout_ms = 3000, }) end,
  { desc = "Format buffer" })

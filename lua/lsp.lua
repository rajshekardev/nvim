local servers = {
  "lua_ls",
  "ols",
}

for _, server in ipairs(servers) do
  vim.lsp.config(server, require("lsp." .. server))
  vim.lsp.enable(server)
end


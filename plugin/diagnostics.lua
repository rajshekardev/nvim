
-- lua/diagnostics.lua
-- Native Neovim diagnostics configuration

local diagnostic = vim.diagnostic

-- --------------------------------------------------
-- Appearance
-- --------------------------------------------------

diagnostic.config({
  severity_sort = true,
  underline = true,

  signs = {
    text = {
      [diagnostic.severity.ERROR] = " ",
      [diagnostic.severity.WARN]  = " ",
      [diagnostic.severity.INFO]  = " ",
      [diagnostic.severity.HINT]  = " ",
    },
    numhl = {
      [diagnostic.severity.ERROR] = "DiagnosticSignError",
      [diagnostic.severity.WARN]  = "DiagnosticSignWarn",
      [diagnostic.severity.INFO]  = "DiagnosticSignInfo",
      [diagnostic.severity.HINT]  = "DiagnosticSignHint",
    },
  },

  virtual_text = {
    current_line = true,
    spacing = 2,
    source = "if_many",
    prefix = "●",
  },

  virtual_lines = false,

  float = {
    border = "rounded",
    source = true,
    header = "",
    prefix = "",
    focusable = true,
  },

  update_in_insert = false,
})

-- --------------------------------------------------
-- Diagnostic navigation
-- --------------------------------------------------

vim.keymap.set("n", "]d", function() diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })

vim.keymap.set("n", "[d", function() diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous diagnostic" })

vim.keymap.set("n", "]D", function() diagnostic.jump({ count = 1, float = true,
    severity = { min = diagnostic.severity.HINT },
  })
  -- Use native last-diagnostic navigation below instead.
  local items = diagnostic.get(0)
  if #items > 0 then
    vim.api.nvim_win_set_cursor(0, {
      items[#items].lnum + 1,
      items[#items].col,
    })
  end
end, { desc = "Last diagnostic in file" })

vim.keymap.set("n", "[D", function()
  local items = diagnostic.get(0)
  if #items > 0 then
    vim.api.nvim_win_set_cursor(0, {
      items[1].lnum + 1,
      items[1].col,
    })
  end
end, { desc = "First diagnostic in file" })

-- --------------------------------------------------
-- Diagnostic lists
-- --------------------------------------------------

vim.keymap.set("n", "<leader>xd", function() diagnostic.setloclist({ open = true, severity = nil, }) end, { desc = "File diagnostics" })

vim.keymap.set("n", "<leader>xx", function() diagnostic.setqflist({ open = true, }) end, { desc = "Project diagnostics" })

-- --------------------------------------------------
-- Diagnostic details
-- --------------------------------------------------

vim.keymap.set("n", "<leader>cd", function()
  diagnostic.open_float(nil, {
    scope = "cursor",
    border = "rounded",
    source = true,
    focusable = true,
  })
end, { desc = "Show diagnostic details" })

-- --------------------------------------------------
-- Code actions
-- --------------------------------------------------

vim.keymap.set({ "n", "v" }, "<leader>ca", function() vim.lsp.buf.code_action() end, { desc = "Code actions" })

-- --------------------------------------------------
-- Quickfix navigation
-- --------------------------------------------------

vim.keymap.set("n", "<leader>ql", "<cmd>copen<CR>", { desc = "list quickfix item", silent = true, })
vim.keymap.set("n", "<leader>qc", "<cmd>copen<CR>", { desc = "list quickfix item", silent = true, })
vim.keymap.set("n", "<leader>qn", "<cmd>cnext<CR>", { desc = "Next quickfix item", silent = true, })
vim.keymap.set("n", "<leader>qp", "<cmd>cprev<CR>", { desc = "Previous quickfix item", silent = true, })

-- --------------------------------------------------
-- Location list navigation
-- --------------------------------------------------

vim.keymap.set("n", "]l", "<cmd>lnext<CR>", { desc = "Next location item", silent = true, })
vim.keymap.set("n", "[l", "<cmd>lprev<CR>", { desc = "Previous location item", silent = true, })

vim.keymap.set("n", "<leader>xa", ":xa<cr>", { desc = "Find files", }) -- exit
vim.keymap.set("n", "<leader>term", ":terminal<cr>", { desc = "open terminal", })
vim.keymap.set("t", "<C-q>", [[exit<CR>]], { desc = "Exit terminal" })

vim.keymap.set("n", "<leader>ff", ":find ", { desc = "Find files", })               -- Find files
vim.keymap.set("n", "<leader>fb", ":buffer ", { desc = "Find buffers", })           -- Find buffers
vim.keymap.set("n", "<leader>lb", ":buffers<cr>", { desc = "List all buffers", })   -- list buffers
vim.keymap.set("n", "<leader>nb", ":bnext<cr>", { desc = "next buffers", })         -- next buffers
vim.keymap.set("n", "<leader>pb", ":bprevious<cr>", { desc = "previous buffers", }) -- previous buffers

vim.keymap.set("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition", })   -- go to defintion

for i = 1, 9 do
  vim.keymap.set("n", "<leader>b" .. i, function()
    vim.cmd.buffer(i)
  end, {
    desc = "Switch to buffer " .. i,
  })
end

-- sessions
vim.keymap.set("n", "<leader>ss", ":detach!<cr>", { desc = "previous buffers", }) -- previous buffers
vim.keymap.set("n", "<leader>sc", ":connect<cr>", { desc = "previous buffers", }) -- previous buffers

-- code
vim.keymap.set("n", "<leader>cf", function() vim.lsp.buf.format({ async = false, timeout_ms = 3000, }) end,
  { desc = "Format buffer" })

-- Directory explorer: vim-style keymaps, listing shaping and statusline.
local buffer = require("explorer.buffer")
local clipboard = require("explorer.clipboard")
local create = require("explorer.create")
local delete = require("explorer.delete")
local listing = require("explorer.listing")
local rename = require("explorer.rename")
local statusline = require("explorer.statusline")

vim.api.nvim_create_autocmd("User", {
  pattern = "DirReadPost",
  callback = listing.render,
})

-- Single source of truth for both buffer keymaps and the statusline hints.
local spec = {
  { "yy", "copy", clipboard.yank },
  { "p", "paste", clipboard.paste },
  { "dd", "delete", delete.delete },
  { "i", "rename", rename.rename },
  { "a", "new file", function(buf) create.create(buf, "file") end },
  { "A", "new folder", function(buf) create.create(buf, "directory") end },
  { "r", "reload", buffer.refresh },
  { "gh", "hidden", listing.toggle_hidden },
  { "<CR>", "open", "<Plug>(nvim-dir-open)" },
  { "o", "side split", function(buf)
    local item = buffer.entry(buf)
    if item then vim.cmd.vsplit(vim.fn.fnameescape(item.path)) end
  end },
  { "-", "up", "<Plug>(nvim-dir-up)" },
}

statusline.setup(spec)

vim.api.nvim_create_autocmd("FileType", {
  pattern = "directory",
  callback = function(ev)
    local buf = ev.buf
    local opts = { buffer = buf, silent = true, noremap = true }

    -- Reserve Vim's y/d operators so yy and dd trigger immediately.
    vim.keymap.set("n", "y", "<Nop>", opts)
    vim.keymap.set("n", "d", "<Nop>", opts)

    for _, item in ipairs(spec) do
      local lhs, desc, action = item[1], item[2], item[3]
      local rhs = type(action) == "function" and function() action(buf) end or action
      vim.keymap.set("n", lhs, rhs, vim.tbl_extend("force", opts, { desc = desc }))
    end

    statusline.attach()
  end,
})

vim.api.nvim_create_autocmd("BufEnter", { callback = statusline.attach })
vim.api.nvim_create_autocmd("BufLeave", { callback = statusline.detach })

-- Directory navigation
vim.keymap.set("n", "<leader>E", function()
  vim.cmd.edit(vim.fn.fnameescape(vim.fn.getcwd(-1, -1)))
end, {
  desc = "Browse working directory",
})

vim.keymap.set("n", "<leader>e", function()
  local file = vim.api.nvim_buf_get_name(0)
  local dir = vim.fn.isdirectory(file) == 1 and file or vim.fs.dirname(file)
  vim.cmd.edit(vim.fn.fnameescape(dir))
end, {
  desc = "Browse file directory",
})

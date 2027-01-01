-- Native floating picker for listed buffers.
if type(package.loaded["file_picker.buffer"]) == "table" then return end

local picker = require("tree")
local M = {}

function M.open()
  local entries = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
      local name = vim.api.nvim_buf_get_name(buf)
      if name ~= "" then
        local path = vim.fn.fnamemodify(name, ":~:.")
        entries[#entries + 1] = { label = path, value = buf }
      end
    end
  end
  table.sort(entries, function(a, b) return a.label:lower() < b.label:lower() end)
  picker.open("Buffers", entries, function(buf)
    if vim.api.nvim_buf_is_valid(buf) then vim.api.nvim_set_current_buf(buf) end
  end)
end

vim.keymap.set("n", "<leader>fb", M.open, { desc = "Find buffer" })

package.loaded["file_picker.buffer"] = M
return M

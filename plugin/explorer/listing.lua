-- Neovim sources plugin/explorer/*.lua directly; keep module state single-instance.
if type(package.loaded["explorer.listing"]) == "table" then return end

-- Shaping of the native directory listing (DirReadPost).
local buffer = require("explorer.buffer")
local M = {}

--- Hide dot-prefixed entries unless toggled, and sort directories last.
---@param ev table
function M.render(ev)
  local buf = ev.buf
  if not vim.api.nvim_buf_is_valid(buf) then return end

  local show_hidden = vim.b[buf].explorer_show_hidden == true
  local files, dirs = {}, {}
  for _, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
    if show_hidden or line:sub(1, 1) ~= "." then
      if line:sub(-1) == "/" then
        dirs[#dirs + 1] = line
      else
        files[#files + 1] = line
      end
    end
  end

  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.list_extend(files, dirs))
end

---@param buf integer
function M.toggle_hidden(buf)
  vim.b[buf].explorer_show_hidden = not (vim.b[buf].explorer_show_hidden == true)
  buffer.refresh(buf)
end

package.loaded["explorer.listing"] = M
return M

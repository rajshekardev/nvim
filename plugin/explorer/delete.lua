-- Neovim sources plugin/explorer/*.lua directly; keep module state single-instance.
if type(package.loaded["explorer.delete"]) == "table" then return end

-- Delete the entry under the cursor after confirmation.
local fs = require("explorer.fs")
local buffer = require("explorer.buffer")
local prompt = require("explorer.prompt")
local M = {}

---@param buf integer
function M.delete(buf)
  local item = buffer.entry(buf)
  if not item then return end

  prompt.confirm("Delete " .. item.name .. "? [y/N]", function()
    local ok, err = fs.remove(item.path)
    if not ok then
      return buffer.notify(err or "Delete failed: " .. item.name, vim.log.levels.ERROR)
    end
    buffer.refresh(buf)
  end)
end

package.loaded["explorer.delete"] = M
return M

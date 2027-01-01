-- Neovim sources plugin/explorer/*.lua directly; keep module state single-instance.
if type(package.loaded["explorer.rename"]) == "table" then return end

-- Rename the entry under the cursor.
local uv = vim.uv
local fs = require("explorer.fs")
local buffer = require("explorer.buffer")
local prompt = require("explorer.prompt")
local M = {}

---@param buf integer
function M.rename(buf)
  local item = buffer.entry(buf)
  if not item then return end

  prompt.open({
    title = "Rename " .. item.name,
    default = item.name,
    on_confirm = function(raw)
      local name = vim.trim(raw)
      if name == "" or name == item.name then return end

      local clean = fs.safe_relative(name)
      if not clean then
        return buffer.notify("Invalid name: " .. name, vim.log.levels.ERROR)
      end

      local target = vim.fs.joinpath(buffer.current_dir(buf), clean)
      if fs.exists(target) then
        return buffer.notify("Destination already exists", vim.log.levels.ERROR)
      end

      local ok, err = uv.fs_rename(item.path, target)
      if not ok then
        return buffer.notify(err or "Rename failed", vim.log.levels.ERROR)
      end

      buffer.refresh(buf)
      buffer.select(buf, vim.fs.basename(clean))
    end,
  })
end

package.loaded["explorer.rename"] = M
return M

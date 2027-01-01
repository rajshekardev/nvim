-- Neovim sources plugin/explorer/*.lua directly; keep module state single-instance.
if type(package.loaded["explorer.clipboard"]) == "table" then return end

-- Yank (yy) and paste (p) directory entries, duplicating on name collisions.
local fs = require("explorer.fs")
local buffer = require("explorer.buffer")
local M = {}

---@type { name: string, path: string, is_dir: boolean }?
local reg

---@param buf integer
function M.yank(buf)
  local item = buffer.entry(buf)
  if not item then return end
  reg = item
  buffer.notify("Yanked: " .. item.name)
end

---@param buf integer
function M.paste(buf)
  if not reg then
    return buffer.notify("Clipboard is empty", vim.log.levels.WARN)
  end
  if not fs.exists(reg.path) then
    reg = nil
    return buffer.notify("Source no longer exists", vim.log.levels.ERROR)
  end

  local target, name = fs.unique_path(buffer.current_dir(buf), reg.name)
  local ok, err = fs.copy_path(reg.path, target)
  if not ok then
    return buffer.notify(err or "Copy failed", vim.log.levels.ERROR)
  end

  buffer.refresh(buf)
  buffer.select(buf, name)
  buffer.notify("Pasted: " .. name)
end

package.loaded["explorer.clipboard"] = M
return M

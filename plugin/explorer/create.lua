-- Neovim sources plugin/explorer/*.lua directly; keep module state single-instance.
if type(package.loaded["explorer.create"]) == "table" then return end

-- Create a new file or folder in the current directory.
local uv = vim.uv
local fs = require("explorer.fs")
local buffer = require("explorer.buffer")
local prompt = require("explorer.prompt")
local M = {}

---@param buf integer
---@param kind "file"|"directory"
function M.create(buf, kind)
  local is_dir = kind == "directory"
  prompt.open({
    title = is_dir and "New folder" or "New file",
    on_confirm = function(raw)
      local name = vim.trim(raw)
      if name == "" then return end

      local clean = fs.safe_relative(name)
      if not clean then
        return buffer.notify("Invalid name: " .. name, vim.log.levels.ERROR)
      end

      local path = vim.fs.joinpath(buffer.current_dir(buf), clean)
      if fs.exists(path) then
        return buffer.notify("Already exists: " .. name, vim.log.levels.WARN)
      end

      if not fs.mkdir(vim.fs.dirname(path)) then
        return buffer.notify("Cannot create parent folder", vim.log.levels.ERROR)
      end

      if is_dir then
        if not fs.mkdir(path) then
          return buffer.notify("Cannot create folder: " .. name, vim.log.levels.ERROR)
        end
      else
        local fd, err = uv.fs_open(path, "wx", 420)
        if not fd then
          return buffer.notify(err or "Cannot create file", vim.log.levels.ERROR)
        end
        uv.fs_close(fd)
      end

      buffer.refresh(buf)
      buffer.select(buf, vim.fs.basename(clean))
    end,
  })
end

package.loaded["explorer.create"] = M
return M

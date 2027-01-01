-- Neovim sources plugin/explorer/*.lua directly; keep module state single-instance.
if type(package.loaded["explorer.buffer"]) == "table" then return end

-- Buffer/cursor helpers for the directory explorer.
local M = {}

function M.notify(message, level)
  vim.notify(message, level or vim.log.levels.INFO)
end

---@param buf integer
---@return string
function M.current_dir(buf)
  return vim.fs.normalize(vim.api.nvim_buf_get_name(buf))
end

--- Return the entry under the cursor as { name, path, is_dir }.
---@param buf integer
---@return { name: string, path: string, is_dir: boolean }?
function M.entry(buf)
  local row = vim.api.nvim_win_get_cursor(0)[1]
  local line = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)[1]
  if not line or line == "" then return nil end

  local is_dir = line:sub(-1) == "/"
  local name = is_dir and line:sub(1, -2) or line
  if name == "" or name == "." or name == ".." then return nil end

  return {
    name = name,
    path = vim.fs.joinpath(M.current_dir(buf), name),
    is_dir = is_dir,
  }
end

--- Reload a directory listing through Neovim's BufReadCmd handler.
---@param buf integer
function M.refresh(buf)
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_call(buf, function()
      vim.cmd.edit({ bang = true })
    end)
  end
end

--- Move the cursor to the line for {name} in the current listing.
---@param buf integer
---@param name string
function M.select(buf, name)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  local pattern = "^\\V" .. vim.fn.escape(name, "\\") .. "\\m$"
  vim.fn.search(pattern, "cw")
end

package.loaded["explorer.buffer"] = M
return M

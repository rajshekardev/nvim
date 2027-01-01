-- Neovim sources plugin/explorer/*.lua directly; keep module state single-instance.
if type(package.loaded["explorer.fs"]) == "table" then return end

-- Filesystem primitives for the directory explorer.
local uv = vim.uv
local M = {}

function M.exists(path)
  return uv.fs_lstat(path) ~= nil
end

function M.mkdir(path)
  if M.exists(path) then
    return vim.fn.isdirectory(path) == 1
  end
  return pcall(vim.fs.mkdir, path, { parents = true })
    or vim.fn.isdirectory(path) == 1
end

--- Reject absolute or escaping paths; return a normalized relative name.
---@param name string
---@return string?
function M.safe_relative(name)
  local clean = name:gsub("\\", "/"):gsub("^./", "")
  if clean == "" or clean:sub(1, 1) == "/" or clean:match("^%a:") then
    return nil
  end
  for part in vim.gsplit(clean, "/") do
    if part == ".." then return nil end
  end
  return clean
end

--- Split a filename into stem and extension (leading dot stays in the stem).
---@param name string
---@return string, string
local function split_name(name)
  local dot = name:reverse():find("%.")
  if not dot then return name, "" end
  local pos = #name - dot + 1
  if pos == 1 then return name, "" end
  return name:sub(1, pos - 1), name:sub(pos)
end

--- Produce a non-colliding destination, duplicating as `name-copy`, `name-copy-2`, ...
---@param dir string
---@param name string
---@return string path, string new_name
function M.unique_path(dir, name)
  local path = vim.fs.joinpath(dir, name)
  if not M.exists(path) then
    return path, name
  end

  local stem, ext = split_name(name)
  local candidate = stem .. "-copy" .. ext
  local n = 2
  while M.exists(vim.fs.joinpath(dir, candidate)) do
    candidate = stem .. "-copy-" .. n .. ext
    n = n + 1
  end
  return vim.fs.joinpath(dir, candidate), candidate
end

--- Recursively copy files, directories and symlinks.
---@return boolean ok, string? err
function M.copy_path(src, dst)
  local stat = uv.fs_lstat(src)
  if not stat then
    return false, "Source does not exist"
  end

  local src_norm = vim.fs.normalize(src)
  local dst_norm = vim.fs.normalize(dst)
  if stat.type == "directory"
    and (dst_norm == src_norm or dst_norm:sub(1, #src_norm + 1) == src_norm .. "/") then
    return false, "Cannot copy a directory into itself"
  end

  if stat.type == "link" then
    local target = uv.fs_readlink(src)
    if not target then return false, "Cannot read symlink" end
    local ok, err = uv.fs_symlink(target, dst, { dir = vim.fn.isdirectory(src) == 1 })
    return ok ~= nil, err
  end

  if stat.type == "file" then
    local ok, err = uv.fs_copyfile(src, dst)
    return ok ~= nil, err
  end

  if stat.type ~= "directory" then
    return false, "Unsupported filesystem entry"
  end

  local ok, err = uv.fs_mkdir(dst, stat.mode or 493)
  if not ok then return false, err end

  local handle = uv.fs_scandir(src)
  if not handle then return false, "Cannot read directory" end

  while true do
    local name = uv.fs_scandir_next(handle)
    if not name then break end
    local child_ok, child_err = M.copy_path(
      vim.fs.joinpath(src, name),
      vim.fs.joinpath(dst, name)
    )
    if not child_ok then return false, child_err end
  end

  return true
end

--- Remove a file or directory (symlinks are removed without touching the target).
---@return boolean ok, string? err
function M.remove(path)
  local ok, err = pcall(vim.fs.rm, path, { recursive = true })
  if not ok then return false, tostring(err) end
  return true
end

package.loaded["explorer.fs"] = M
return M

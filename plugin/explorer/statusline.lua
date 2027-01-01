-- Neovim sources plugin/explorer/*.lua directly; keep module state single-instance.
if type(package.loaded["explorer.statusline"]) == "table" then return end

-- Bottom statusline showing the explorer keymaps while a directory is open.
local M = {}

---@type string?
local original
---@type string?
local explorer_line

local function build(spec)
  local parts = {}
  for _, item in ipairs(spec) do
    parts[#parts + 1] = "%#Special#" .. item[1] .. "%#Normal# " .. item[2]
  end
  return " " .. table.concat(parts, "   ") .. " %= %#Comment#%f "
end

---@param spec table[]
function M.setup(spec)
  original = vim.o.statusline
  explorer_line = build(spec)
  if vim.bo.filetype == "directory" then
    vim.o.statusline = explorer_line
  end
end

function M.attach()
  if vim.bo.filetype == "directory" then
    if explorer_line and vim.o.statusline ~= explorer_line then
      vim.o.statusline = explorer_line
    end
  elseif vim.o.statusline ~= explorer_line then
    original = vim.o.statusline
  end
end

function M.detach()
  if explorer_line and vim.o.statusline == explorer_line and original then
    vim.o.statusline = original
  end
end

package.loaded["explorer.statusline"] = M
return M

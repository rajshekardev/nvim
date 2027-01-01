
-- Native floating file picker. ripgrep supplies paths; Neovim renders and
-- filters them so the UI stays entirely inside the editor.
if type(package.loaded["file_picker.tree"]) == "table" then return end

local api = vim.api
local M = {}

local function fuzzy_score(text, query)
  text = text:lower()
  query = query:lower()
  if query == "" then return 0 end

  local at, score, streak = 1, 0, 0
  for i = 1, #query do
    local char = query:sub(i, i)
    local found = text:find(char, at, true)
    if not found then return nil end
    if found == at then
      streak = streak + 1
      score = score + 10 + streak * 3
    else
      streak = 0
      score = score - (found - at)
    end
    if found == 1 or text:sub(found - 1, found - 1):match("[/_.%- ]") then
      score = score + 8
    end
    at = found + 1
  end
  return score - #text * 0.01
end

---@param title string
---@param entries { label: string, value: any }[]
---@param on_choice fun(value: any)
function M.open(title, entries, on_choice)
  local origin_win = api.nvim_get_current_win()
  local width = math.min(90, math.max(36, vim.o.columns - 10))
  local height = math.min(14, math.max(4, vim.o.lines - 8))
  local row = math.max(1, math.floor((vim.o.lines - height - 4) / 2))
  local col = math.max(0, math.floor((vim.o.columns - width) / 2))
  local input = api.nvim_create_buf(false, true)
  local results = api.nvim_create_buf(false, true)
  for _, buf in ipairs({ input, results }) do
    api.nvim_set_option_value("bufhidden", "wipe", { buf = buf })
    api.nvim_set_option_value("swapfile", false, { buf = buf })
    api.nvim_set_option_value("modifiable", true, { buf = buf })
  end
  api.nvim_buf_set_lines(input, 0, -1, false, { "" })
  api.nvim_buf_set_lines(results, 0, -1, false, { "" })

  local input_win = api.nvim_open_win(input, true, {
    relative = "editor", width = width, height = 1, row = row, col = col,
    border = "rounded", style = "minimal", title = " " .. title .. " ", title_pos = "center",
  })
  local result_win = api.nvim_open_win(results, false, {
    relative = "editor", width = width, height = height, row = row + 2, col = col,
    border = "rounded", style = "minimal", title = " matches ", title_pos = "left",
  })
  api.nvim_set_option_value("number", false, { win = result_win })
  api.nvim_set_option_value("wrap", false, { win = result_win })

  local closed, matches, selected = false, {}, 1
  local function close()
    if closed then return end
    closed = true
    if api.nvim_win_is_valid(input_win) then api.nvim_win_close(input_win, true) end
    if api.nvim_win_is_valid(result_win) then api.nvim_win_close(result_win, true) end
    if api.nvim_win_is_valid(origin_win) then
      api.nvim_set_current_win(origin_win)
      vim.cmd("stopinsert")
    end
  end

  local function choose()
    local item = matches[selected]
    close()
    if item then on_choice(item.value) end
  end

  local function render()
    local query = api.nvim_buf_get_lines(input, 0, 1, false)[1] or ""
    matches = {}
    for _, item in ipairs(entries) do
      local score = fuzzy_score(item.label, query)
      if score then matches[#matches + 1] = { label = item.label, value = item.value, score = score } end
    end
    table.sort(matches, function(a, b)
      if a.score == b.score then return a.label < b.label end
      return a.score > b.score
    end)
    selected = math.min(selected, math.max(1, #matches))

    local first = math.max(1, selected - math.floor(height / 2))
    first = math.min(first, math.max(1, #matches - height + 1))
    local lines = {}
    for i = first, math.min(#matches, first + height - 1) do
      lines[#lines + 1] = matches[i].label
    end
    if #lines == 0 then lines[1] = "No matches" end
    api.nvim_set_option_value("modifiable", true, { buf = results })
    api.nvim_buf_set_lines(results, 0, -1, false, lines)
    api.nvim_set_option_value("modifiable", false, { buf = results })
    if api.nvim_win_is_valid(result_win) then
      api.nvim_win_set_cursor(result_win, { math.max(1, math.min(selected - first + 1, #lines)), 0 })
    end
  end

  local function move(delta)
    selected = math.max(1, math.min(#matches, selected + delta))
    render()
  end
  local function bind(lhs, fn)
    vim.keymap.set({ "i", "n" }, lhs, fn, { buffer = input, silent = true, nowait = true })
    vim.keymap.set("n", lhs, fn, { buffer = results, silent = true, nowait = true })
  end
  bind("<CR>", choose)
  bind("<Esc>", close)
  bind("<C-c>", close)
  bind("<C-n>", function() move(1) end)
  bind("<C-p>", function() move(-1) end)
  vim.keymap.set("n", "j", function() move(1) end, { buffer = results, silent = true })
  vim.keymap.set("n", "k", function() move(-1) end, { buffer = results, silent = true })
  vim.keymap.set("n", "q", close, { buffer = results, silent = true })

  api.nvim_create_autocmd("TextChangedI", { buffer = input, callback = function()
    selected = 1
    render()
  end })
  api.nvim_create_autocmd("BufWipeout", { buffer = input, once = true, callback = function()
    if not closed then close() end
  end })
  render()
  vim.cmd("startinsert")
end

function M.files()
  local has_rg = vim.fn.executable("rg") == 1
  local has_fzf = vim.fn.executable("fzf") == 1
  if not has_rg and not has_fzf then
    vim.notify("Install ripgrep (rg) or fzf, then restart Neovim to use the file picker.", vim.log.levels.WARN, { title = "File picker" })
    return
  end
  local root = vim.fn.getcwd()
  local command = has_rg
    and { "rg", "--files", "--hidden", "-g", "!.git", "-g", "!**/.git/**" }
    or { "fzf", "--walker=file,dir", "--filter", "" }
  vim.system(command, { cwd = root, text = true }, function(result)
    vim.schedule(function()
      if result.code ~= 0 and not result.stdout then
        vim.notify(result.stderr or "ripgrep could not list files", vim.log.levels.ERROR)
        return
      end
      local entries = {}
      for path in (result.stdout or ""):gmatch("[^\r\n]+") do
        entries[#entries + 1] = { label = path, value = path }
      end
      M.open("Find file · " .. vim.fs.basename(root), entries, function(path)
        vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(root, path)))
      end)
    end)
  end)
end

function M.grep()
  if vim.fn.executable("rg") ~= 1 then
    vim.notify("Install ripgrep (rg) to search file contents.", vim.log.levels.WARN, { title = "Search file contents" })
    return
  end

  require("explorer.prompt").open({
    title = "Search file contents",
    on_confirm = function(query)
      query = vim.trim(query)
      if query == "" then return end

      local root = vim.fn.getcwd()
      vim.system({
        "rg", "--line-number", "--column", "--no-heading", "--color", "never",
        "--hidden", "-g", "!.git", "-g", "!**/.git/**", "--", query,
      }, { cwd = root, text = true }, function(result)
        vim.schedule(function()
          if result.code and result.code > 1 then
            vim.notify(result.stderr or "ripgrep search failed", vim.log.levels.ERROR, { title = "Search file contents" })
            return
          end

          local entries = {}
          for line in (result.stdout or ""):gmatch("[^\r\n]+") do
            local path, row, column, text = line:match("^(.-):(%d+):(%d+):(.*)$")
            if path then
              local label = string.format("%s:%s:%s: %s", path, row, column, text)
              entries[#entries + 1] = {
                label = label,
                value = { path = path, row = tonumber(row), column = tonumber(column) },
              }
            end
          end

          M.open("Grep · " .. query, entries, function(match)
            vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(root, match.path)))
            api.nvim_win_set_cursor(0, { match.row, math.max(0, match.column - 1) })
          end)
        end)
      end)
    end,
  })
end

vim.keymap.set("n", "<leader>ff", M.files, { desc = "Find file" })
vim.keymap.set("n", "<leader>fg", M.grep, { desc = "Search file contents" })
vim.keymap.set({ "n", "v" }, "<leader>fca", function() M.code_actions() end, { desc = "Find code action" })

function M.code_actions()
  local original_select = vim.ui.select
  local intercepted = false
  vim.ui.select = function(items, opts, callback)
    if intercepted or (opts and opts.kind ~= "codeaction") then
      return original_select(items, opts, callback)
    end
    intercepted = true
    vim.ui.select = original_select
    local entries = {}
    for _, action in ipairs(items) do
      entries[#entries + 1] = { label = action.title, value = action }
    end
    M.open("Code actions", entries, function(action) callback(action) end)
  end
  vim.lsp.buf.code_action()
  vim.defer_fn(function()
    if not intercepted then vim.ui.select = original_select end
  end, 10000)
end

package.loaded["file_picker.tree"] = M
return M

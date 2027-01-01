-- Neovim sources plugin/explorer/*.lua directly; keep module state single-instance.
if type(package.loaded["explorer.prompt"]) == "table" then return end

-- Floating insert-mode prompt for single-line input and yes/no confirmation.
local api = vim.api
local M = {}

---@param opts { title: string, default?: string, on_confirm?: fun(text: string), on_cancel?: fun() }
function M.open(opts)
  local origin_win = api.nvim_get_current_win()
  local width = math.min(60, math.max(24, vim.o.columns - 8))
  local buf = api.nvim_create_buf(false, true)
  api.nvim_set_option_value("bufhidden", "wipe", { buf = buf })
  api.nvim_set_option_value("swapfile", false, { buf = buf })
  api.nvim_buf_set_lines(buf, 0, -1, false, { opts.default or "" })

  local win = api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = 1,
    row = math.floor(vim.o.lines / 2),
    col = math.floor((vim.o.columns - width) / 2),
    border = "rounded",
    style = "minimal",
    noautocmd = true,
    title = " " .. opts.title .. " ",
    title_pos = "center",
  })

  local closed = false
  local function close()
    if closed then return end
    closed = true
    if api.nvim_win_is_valid(win) then
      api.nvim_win_close(win, true)
    end
    if api.nvim_win_is_valid(origin_win) then
      api.nvim_set_current_win(origin_win)
      vim.cmd("stopinsert")
    end
  end

  local function cancel()
    close()
    if opts.on_cancel then opts.on_cancel() end
  end

  local function submit()
    local text = api.nvim_buf_get_lines(buf, 0, 1, false)[1] or ""
    close()
    if opts.on_confirm then opts.on_confirm(text) end
  end

  local keymap_opts = { buffer = buf, silent = true, nowait = true }
  vim.keymap.set({ "n", "i" }, "<CR>", submit, keymap_opts)
  vim.keymap.set({ "n", "i" }, "<Esc>", cancel, keymap_opts)
  vim.keymap.set({ "n", "i" }, "<C-c>", cancel, keymap_opts)

  api.nvim_create_autocmd("BufWipeout", {
    buffer = buf,
    once = true,
    callback = function()
      if not closed then
        closed = true
        if opts.on_cancel then opts.on_cancel() end
      end
    end,
  })

  vim.cmd("startinsert!")
end

---@param title string
---@param yes fun()
function M.confirm(title, yes)
  M.open({
    title = title,
    on_confirm = function(answer)
      if answer:lower() == "y" then yes() end
    end,
  })
end

package.loaded["explorer.prompt"] = M
return M

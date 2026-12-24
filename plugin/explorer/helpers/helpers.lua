-- Directory file operations
local uv = vim.uv
local clipboard = nil

local function notify(message, level)
    vim.notify(message, level or vim.log.levels.INFO)
end

local function current_dir(buf)
    return vim.fs.normalize(vim.api.nvim_buf_get_name(buf))
end

local function refresh(buf)
    if vim.api.nvim_buf_is_valid(buf) then
        vim.api.nvim_buf_call(buf, function()
            vim.cmd.edit({ bang = true })
        end)
    end
end

local function entry(buf)
    local row = vim.api.nvim_win_get_cursor(0)[1]
    local name = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)[1]

    if not name or name == "" then
        return nil
    end

    -- Directories are displayed with a trailing slash.
    name = name:gsub("/$", "")

    if name == "" or name == "." or name == ".." then
        return nil
    end

    return name, vim.fs.joinpath(current_dir(buf), name)
end

local function exists(path)
    return uv.fs_lstat(path) ~= nil
end

local function make_directory(path)
    return vim.fn.mkdir(path, "p") == 1
        or uv.fs_stat(path) ~= nil
end

-- Recursive copy supporting files, directories and symlinks.
local function copy_path(src, dst)
    local stat = uv.fs_lstat(src)

    if stat and stat.type == "directory" then
        local prefix = src:gsub("/+$", "") .. "/"

        if dst:sub(1, #prefix) == prefix then
            return notify("Cannot copy a directory into itself", vim.log.levels.ERROR)
        end
    end

    if not stat then
        return false, "Source does not exist"
    end

    if stat.type == "link" then
        local target = uv.fs_readlink(src)
        if not target then
            return false, "Cannot read symlink"
        end

        local ok, err = uv.fs_symlink(target, dst)
        return ok ~= nil, err
    end

    if stat.type == "file" then
        local ok, err = uv.fs_copyfile(src, dst)
        return ok ~= nil, err
    end

    if stat.type ~= "directory" then
        return false, "Unsupported filesystem entry"
    end

    local ok, err = uv.fs_mkdir(dst, stat.mode)
    if not ok then
        return false, err
    end

    local handle = uv.fs_scandir(src)
    if not handle then
        return false, "Cannot read directory"
    end

    while true do
        local name = uv.fs_scandir_next(handle)
        if not name then
            break
        end

        local success, message = copy_path(
            vim.fs.joinpath(src, name),
            vim.fs.joinpath(dst, name)
        )

        if not success then
            return false, message
        end
    end

    return true
end

-- Create file
local function create_file(buf)
    local name = vim.fn.input("Create file: ")
    if name == "" then return end

    local path = vim.fs.joinpath(current_dir(buf), name)
    local parent = vim.fs.dirname(path)

    if exists(path) then
        return notify("Already exists: " .. name, vim.log.levels.WARN)
    end

    if not make_directory(parent) then
        return notify("Cannot create parent directory", vim.log.levels.ERROR)
    end

    local fd, err = uv.fs_open(path, "wx", 420)
    if not fd then
        return notify(err or "Cannot create file", vim.log.levels.ERROR)
    end

    uv.fs_close(fd)
    refresh(buf)
end

-- Create directory
local function create_directory(buf)
    local name = vim.fn.input("Create directory: ")
    if name == "" then return end

    local path = vim.fs.joinpath(current_dir(buf), name)

    if exists(path) then
        return notify("Already exists: " .. name, vim.log.levels.WARN)
    end

    if not make_directory(path) then
        return notify("Cannot create directory", vim.log.levels.ERROR)
    end

    refresh(buf)
end

-- Rename file or directory
local function rename_entry(buf)
    local name, old = entry(buf)
    if not name then return end

    local new = vim.fn.input("Rename to: ", name)
    if new == "" or new == name then return end

    local target = vim.fs.joinpath(current_dir(buf), new)

    if exists(target) then
        return notify("Destination already exists", vim.log.levels.ERROR)
    end

    local ok, err = uv.fs_rename(old, target)
    if not ok then
        return notify(err or "Rename failed", vim.log.levels.ERROR)
    end

    refresh(buf)
end

-- Delete file or directory
local function delete_entry(buf)
    local name, path = entry(buf)
    if not name then return end

    if vim.fn.confirm("Delete " .. name .. "?", "&Yes\n&No", 2) ~= 1 then
        return
    end

    local is_dir = vim.fn.isdirectory(path) == 1
    local result = vim.fn.delete(path, is_dir and "rf" or "")

    if result ~= 0 then
        return notify("Delete failed: " .. name, vim.log.levels.ERROR)
    end

    refresh(buf)
end

-- Copy
local function copy_entry(buf, cut)
    local name, path = entry(buf)
    if not name then return end

    clipboard = {
        path = path,
        name = name,
        cut = cut,
    }

    notify((cut and "Cut: " or "Copied: ") .. name)
end

-- Paste
local function paste_entry(buf)
    if not clipboard then
        return notify("Clipboard is empty", vim.log.levels.WARN)
    end

    local source = clipboard.path
    local target = vim.fs.joinpath(current_dir(buf), clipboard.name)

    if not exists(source) then
        clipboard = nil
        return notify("Source no longer exists", vim.log.levels.ERROR)
    end

    if vim.fs.normalize(source) == vim.fs.normalize(target) then
        return notify("Source and destination are identical", vim.log.levels.WARN)
    end

    if clipboard.cut then
        local ok, err = uv.fs_rename(source, target)

        if not ok then
            return notify(err or "Move failed", vim.log.levels.ERROR)
        end

        clipboard = nil
    else
        if exists(target) then
            return notify("Destination already exists", vim.log.levels.ERROR)
        end

        local ok, err = copy_path(source, target)

        if not ok then
            return notify(err or "Copy failed", vim.log.levels.ERROR)
        end
    end

    refresh(buf)
end

return {
    notify = notify,
    current_dir = current_dir,
    refresh = refresh,
    entry = entry,
    exists = exists,
    make_directory = make_directory,
    copy_path = copy_path,
    create_file = create_file,
    create_directory = create_directory,
    rename_entry = rename_entry,
    delete_entry = delete_entry,
    copy_entry = copy_entry,
    paste_entry = paste_entry,
}

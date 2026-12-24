-- Hidden files toggle
local show_hidden = {}

vim.api.nvim_create_autocmd("User", {
    pattern = "DirReadPost",
    callback = function(ev)
        local buf = ev.buf
        if not vim.api.nvim_buf_is_valid(buf) then return end

        local dir = vim.api.nvim_buf_get_name(buf)
        local hidden = show_hidden[buf] == true

        if not hidden then
            local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
            local filtered = {}

            for _, line in ipairs(lines) do
                if line:sub(1, 1) ~= "." then
                    table.insert(filtered, line)
                end
            end

            vim.api.nvim_buf_set_lines(buf, 0, -1, false, filtered)
        end
    end,
})

vim.api.nvim_create_autocmd("FileType", {
    pattern = "directory",
    callback = function(ev)
        vim.keymap.set("n", "gh", function()
            show_hidden[ev.buf] = not show_hidden[ev.buf]
            vim.cmd("edit!")
        end, {
            buffer = ev.buf,
            silent = true,
            desc = "Toggle hidden files",
        })
    end,
})

-- Directory navigation
vim.keymap.set("n", "<leader>E", "<cmd>edit .<cr>", {
    desc = "Browse working directory",
})

vim.keymap.set("n", "<leader>e", function()
    local file = vim.api.nvim_buf_get_name(0)
    local dir = vim.fn.isdirectory(file) == 1
        and file
        or vim.fs.dirname(file)

    vim.cmd.edit(vim.fn.fnameescape(dir))
end, {
    desc = "Browse file directory",
})

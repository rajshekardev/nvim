-- Buffer-local mappings
-- The helper functions live in the "helpers" folder next to this file.

local source = debug.getinfo(1, "S").source
if source:sub(1, 1) == "@" then
    source = source:sub(2)
end
local self_dir = vim.fs.dirname(source)
package.path = self_dir .. "/helpers/?.lua;" .. package.path
local helpers = require("helpers")

vim.api.nvim_create_autocmd("FileType", {
    pattern = "directory",
    callback = function(ev)
        local buf = ev.buf
        local opts = { buffer = buf, silent = true }

        vim.keymap.set("n", "a", function()
            helpers.create_file(buf)
        end, vim.tbl_extend("force", opts, {
            desc = "Create file",
        }))

        vim.keymap.set("n", "d", function()
            helpers.create_directory(buf)
        end, vim.tbl_extend("force", opts, {
            desc = "Create directory",
        }))

        vim.keymap.set("n", "r", function()
            helpers.rename_entry(buf)
        end, vim.tbl_extend("force", opts, {
            desc = "Rename entry",
        }))

        vim.keymap.set("n", "D", function()
            helpers.delete_entry(buf)
        end, vim.tbl_extend("force", opts, {
            desc = "Delete entry",
        }))

        vim.keymap.set("n", "y", function()
            helpers.copy_entry(buf, false)
        end, vim.tbl_extend("force", opts, {
            desc = "Copy entry",
        }))

        vim.keymap.set("n", "x", function()
            helpers.copy_entry(buf, true)
        end, vim.tbl_extend("force", opts, {
            desc = "Cut entry",
        }))

        vim.keymap.set("n", "p", function()
            helpers.paste_entry(buf)
        end, vim.tbl_extend("force", opts, {
            desc = "Paste entry",
        }))
    end,
})

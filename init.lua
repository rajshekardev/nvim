-- global keys
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Lua modules colocated with plugin scripts (plugin/<name>/*.lua)
local plugin_dir = vim.fs.joinpath(vim.fn.stdpath("config"), "plugin")
package.path = vim.fs.joinpath(plugin_dir, "?.lua") .. ";" .. package.path


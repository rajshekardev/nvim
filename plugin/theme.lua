vim.pack.add({
    { src = "https://github.com/rose-pine/neovim", name = "rose-pine" },
})

local transparent = {}
for _, group in ipairs({
    "Normal", "NormalNC", "NormalFloat", "FloatBorder", "FloatTitle",
    "SignColumn", "FoldColumn", "Folded", "LineNr", "EndOfBuffer",
    "WinSeparator", "WinBar", "WinBarNC", "StatusLine", "StatusLineNC",
    "TabLine", "TabLineFill", "TabLineSel", "Pmenu", "PmenuSbar", "MsgArea",
}) do
    transparent[group] = { bg = "none" }
end

require("rose-pine").setup({
    variant = "main",
    styles = { transparency = true },
    highlight_groups = transparent,
})

vim.cmd.colorscheme("rose-pine")

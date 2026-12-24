return {
    cmd = { "rust-analyzer" },
    filetypes = { "rust" },

    root_markers = {
        "Cargo.toml",
        "rust-project.json",
        ".git",
    },

    settings = {
        ["rust-analyzer"] = {
            cargo = {
                allFeatures = true,
                buildScripts = {
                    enable = true,
                },
            },

            procMacro = {
                enable = true,
            },

            checkOnSave = true,

            inlayHints = {
                typeHints = {
                    enable = true,
                },
                parameterHints = {
                    enable = true,
                },
            },
        },
    },
}

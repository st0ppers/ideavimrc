return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    dependencies = {
        "windwp/nvim-ts-autotag",
    },
    config = function()
        -- ensure these language parsers are installed (async, needs tree-sitter-cli)
        require("nvim-treesitter").install({
            "json",
            "javascript",
            "typescript",
            "tsx",
            "yaml",
            "html",
            "css",
            "markdown",
            "markdown_inline",
            "svelte",
            "bash",
            "lua",
            "dockerfile",
            "gitignore",
            "query",
            "vimdoc",
            "c",
            "c_sharp",
            "go",
        })

        -- highlighting and indent are now provided per-buffer, not via setup()
        vim.api.nvim_create_autocmd("FileType", {
            callback = function(args)
                if pcall(vim.treesitter.start, args.buf) then
                    vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                end
            end,
        })

        require("nvim-ts-autotag").setup()
    end,
}

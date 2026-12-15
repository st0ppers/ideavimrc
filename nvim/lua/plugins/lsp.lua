return {
    {
        "williamboman/mason.nvim",
        config = function()
            require("mason").setup()
        end
    },
    {
        "williamboman/mason-lspconfig.nvim",
        config = function()
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls",
                    "clangd",
                    "roslyn_ls",
                    "marksman",
                    "vtsls",
                    "eslint",
                    "html",
                    "cssls",
                },
                -- servers we enable by hand below; don't let mason auto-enable the old ones
                automatic_enable = { exclude = { "ts_ls", "csharp_ls" } },
            })
        end
    },
    {
        "neovim/nvim-lspconfig",
        dependencies = {
            'saghen/blink.cmp',
            {
                "folke/lazydev.nvim",
                opts = {
                    library = {
                        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
                    },
                },
            },
        },
        config = function()
            local keymap = vim.keymap
            -- Capabilities from blink.cmp applied to every server
            vim.lsp.config("*", {
                capabilities = require("blink.cmp").get_lsp_capabilities(),
            })

            -- Server defaults (cmd, filetypes, root markers) come from nvim-lspconfig's lsp/ dir
            vim.lsp.config("roslyn_ls", {
                settings = {
                    ["csharp|inlay_hints"] = {
                        csharp_enable_inlay_hints_for_implicit_object_creation = true,
                        csharp_enable_inlay_hints_for_implicit_variable_types = true,
                        csharp_enable_inlay_hints_for_lambda_parameter_types = true,
                        csharp_enable_inlay_hints_for_types = true,
                        dotnet_enable_inlay_hints_for_parameters = true,
                        dotnet_enable_inlay_hints_for_literal_parameters = true,
                        dotnet_enable_inlay_hints_for_object_creation_parameters = true,
                    },
                },
            })

            local ts_hints = {
                inlayHints = {
                    parameterNames = { enabled = "literals" },
                    variableTypes = { enabled = true },
                    functionLikeReturnTypes = { enabled = true },
                    propertyDeclarationTypes = { enabled = true },
                },
            }
            vim.lsp.config("vtsls", {
                settings = { typescript = ts_hints, javascript = ts_hints },
            })

            vim.lsp.enable({ "html", "cssls", "vtsls", "eslint", "lua_ls", "clangd", "roslyn_ls" })

            vim.lsp.inlay_hint.enable(true)

            -- Pre-start Roslyn when nvim is opened in a folder that directly contains a
            -- .sln/.slnx/.csproj, so the (slow) solution load happens in the background
            -- instead of when the first .cs file is opened. The client is started with
            -- no buffer attached; opening a .cs file later reuses it (same name + root).
            vim.api.nvim_create_autocmd("VimEnter", {
                once = true,
                callback = function()
                    vim.schedule(function()
                        local cwd = vim.uv.cwd()
                        local root = vim.fs.root(cwd, function(name, path)
                            -- only look at cwd itself, not parent folders
                            return path == cwd and name:match("%.slnx?$") ~= nil
                        end) or vim.fs.root(cwd, function(name, path)
                            return path == cwd and name:match("%.csproj$") ~= nil
                        end)
                        if not root then return end

                        local cfg = vim.deepcopy(vim.lsp.config["roslyn_ls"])
                        cfg.name = "roslyn_ls"
                        cfg.root_dir = root
                        vim.lsp.start(cfg, { attach = false })
                    end)
                end,
            })

            --Keymaps
            keymap.set({ "n", "v" }, "<leader>q", function() vim.lsp.buf.hover() end, { desc = "Info from lsp on cursor." })
            keymap.set("n", "<leader>b", vim.lsp.buf.definition, { desc = "Go to definition" })
            keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "Code actions" })
            keymap.set("n", "<leader>i", function() vim.lsp.buf.implementation() end, { desc = "List all implementations" })
            keymap.set("n", "<leader>u", function() vim.lsp.buf.references() end, { desc = "List all references" })
            keymap.set("n", "<leader>nr", function() vim.lsp.buf.rename() end, { desc = "Rename all references" })
            keymap.set("n", "<leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic under cursor" })
        end
    }
}

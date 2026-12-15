return {
    "nvim-neotest/neotest",
    dependencies = {
        "nvim-neotest/nvim-nio",
        "nvim-lua/plenary.nvim",
        "nvim-treesitter/nvim-treesitter",
        "Nsidorenco/neotest-vstest", -- C# (xUnit / NUnit / MSTest)
        "nvim-neotest/neotest-jest", -- TS/JS (Jest)
        "marilari88/neotest-vitest", -- TS/JS (Vitest)
    },
    keys = {
        { "<leader>tn", function() require("neotest").run.run() end,                       desc = "Test: run nearest" },
        { "<leader>tf", function() require("neotest").run.run(vim.fn.expand("%")) end,     desc = "Test: run file" },
        { "<leader>tl", function() require("neotest").run.run_last() end,                  desc = "Test: run last" },
        { "<leader>ts", function() require("neotest").summary.toggle() end,                desc = "Test: toggle summary" },
        { "<leader>to", function() require("neotest").output.open({ enter = true }) end,   desc = "Test: show output" },
        { "<leader>tO", function() require("neotest").output_panel.toggle() end,           desc = "Test: toggle output panel" },
    },
    config = function()
        require("neotest").setup({
            adapters = {
                require("neotest-vstest"),
                require("neotest-jest")({ jestCommand = "npx jest" }),
                require("neotest-vitest"),
            },
        })
    end,
}

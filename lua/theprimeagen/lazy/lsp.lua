return {
    "neovim/nvim-lspconfig",

    dependencies = {
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-cmdline",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-path",
        "hrsh7th/nvim-cmp",
        "j-hui/fidget.nvim",
        "williamboman/mason-lspconfig.nvim",
        "williamboman/mason.nvim",
    },

    config = function()
        ---------------------------------------------------------------------
        -- LSP Capabilities --------------------------------------------------
        ---------------------------------------------------------------------
        local cmp = require("cmp")
        local cmp_lsp = require("cmp_nvim_lsp")

        local capabilities = vim.tbl_deep_extend(
            "force",
            vim.lsp.protocol.make_client_capabilities(),
            cmp_lsp.default_capabilities()
        )

        ---------------------------------------------------------------------
        -- Mason & Fidget ---------------------------------------------------
        ---------------------------------------------------------------------
        require("fidget").setup({})
        require("mason").setup()
        -- Defaults for every server (Neovim 0.11+ vim.lsp.config API)
        vim.lsp.config("*", { capabilities = capabilities })

        vim.lsp.config("lua_ls", {
            settings = {
                Lua = {
                    diagnostics = { globals = { "vim" } },
                    workspace = { checkThirdParty = false },
                    format = {
                        enable = true,
                        defaultConfig = { indent_style = "space", indent_size = "2" },
                    },
                },
            },
        })

        -- mason-lspconfig v2 enables every installed server automatically.
        -- denols is excluded so it doesn't attach alongside ts_ls (the deno
        -- binary stays installed because peek.nvim needs it); stylua is only
        -- used as a conform formatter, not as a language server.
        require("mason-lspconfig").setup({
            ensure_installed = { "lua_ls", "rust_analyzer", "ts_ls", "gopls" },
            automatic_enable = { exclude = { "denols", "stylua" } },
        })

        ---------------------------------------------------------------------
        -- nvim-cmp: Completion ---------------------------------------------
        ---------------------------------------------------------------------
        local cmp_select = { behavior = cmp.SelectBehavior.Select }

        cmp.setup({
            snippet = {
                expand = function(args)
                    vim.snippet.expand(args.body)
                end,
            },
            mapping = cmp.mapping.preset.insert({
                ["<C-n>"] = cmp.mapping.select_next_item(cmp_select),
                ["<C-p>"] = cmp.mapping.select_prev_item(cmp_select),
                ["<C-y>"] = cmp.mapping.confirm({ select = true }),
                ["<C-Space>"] = cmp.mapping.complete(),
            }),
            sources = cmp.config.sources({
                { name = "nvim_lsp" },
            }, {
                { name = "buffer" },
            }),
        })

        ---------------------------------------------------------------------
        -- Diagnostics -------------------------------------------------------
        ---------------------------------------------------------------------
        vim.diagnostic.config({
            float = {
                focusable = false,
                style = "minimal",
                border = "rounded",
                source = true,
                header = "",
                prefix = "",
            },
        })
    end,
}

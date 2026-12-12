-- nvim-treesitter `main` branch (the old `master` branch is archived and
-- breaks on Neovim 0.12+). On `main` the plugin only installs parsers and
-- queries; highlighting and indent are switched on per buffer below.
-- Requires `tree-sitter-cli` (brew install tree-sitter-cli) and a C compiler.

local parsers = {
    "vimdoc", "javascript", "typescript", "tsx", "c", "lua", "rust",
    "jsdoc", "bash", "go", "python", "markdown", "markdown_inline", "templ",
}

local max_filesize = 1024 * 1024 -- 1 MB

local function attach(buf, lang, ft)
    if not vim.api.nvim_buf_is_valid(buf) then
        return
    end
    if not pcall(vim.treesitter.start, buf, lang) then
        return
    end
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    -- previously: additional_vim_regex_highlighting = { "markdown" }
    if ft == "markdown" then
        vim.bo[buf].syntax = "on"
    end
end

return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = ":TSUpdate",
        config = function()
            local ts = require("nvim-treesitter")
            ts.install(parsers)

            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("TreesitterSetup", { clear = true }),
                callback = function(args)
                    local buf, ft = args.buf, args.match
                    local lang = vim.treesitter.language.get_lang(ft)
                    if not lang or lang == "html" then
                        return
                    end

                    local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
                    if ok and stats and stats.size > max_filesize then
                        vim.notify(
                            "File larger than 1MB treesitter disabled for performance",
                            vim.log.levels.WARN,
                            { title = "Treesitter" }
                        )
                        return
                    end

                    if vim.list_contains(ts.get_installed(), lang) then
                        attach(buf, lang, ft)
                    elseif vim.list_contains(ts.get_available(), lang) then
                        -- equivalent of the old auto_install = true
                        ts.install(lang):await(function(err)
                            if not err then
                                vim.schedule(function() attach(buf, lang, ft) end)
                            end
                        end)
                    else
                        -- parsers bundled with Neovim (e.g. query) still work
                        attach(buf, lang, ft)
                    end
                end,
            })
        end,
    },

    {
        "nvim-treesitter/nvim-treesitter-context",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("treesitter-context").setup({
                enable = true, -- Enable this plugin (Can be enabled/disabled later via commands)
                multiwindow = false, -- Enable multiwindow support.
                max_lines = 0, -- How many lines the window should span. Values <= 0 mean no limit.
                min_window_height = 0, -- Minimum editor window height to enable context. Values <= 0 mean no limit.
                line_numbers = true,
                multiline_threshold = 20, -- Maximum number of lines to show for a single context
                trim_scope = "outer", -- Which context lines to discard if `max_lines` is exceeded. Choices: 'inner', 'outer'
                mode = "cursor", -- Line used to calculate context. Choices: 'cursor', 'topline'
                -- Separator between context and content. Should be a single character string, like '-'.
                -- When separator is set, the context will only show up when there are at least 2 lines above cursorline.
                separator = nil,
                zindex = 20, -- The Z-index of the context window
                on_attach = nil, -- (fun(buf: integer): boolean) return false to disable attaching
            })
        end,
    },
}

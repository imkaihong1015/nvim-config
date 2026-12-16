vim.pack.add({
    "https://github.com/xeluxee/competitest.nvim",
    "https://github.com/lukas-reineke/indent-blankline.nvim",
    "https://github.com/MunifTanjim/nui.nvim",
})

local ruff_venv = vim.fn.stdpath("data") .. "/ruff-venv"
local ruff_bin = ruff_venv .. "/bin/ruff"
if vim.fn.executable(ruff_bin) == 0 then
  vim.notify("Setting up ruff venv...", vim.log.levels.INFO)
  vim.fn.system({ "python3", "-m", "venv", ruff_venv })
  vim.fn.system({ ruff_venv .. "/bin/pip", "install", "ruff" })
end

-- Show the actual line number on the current line
vim.opt.number = true

-- Show distances from the current line on other lines
vim.opt.relativenumber = true

-- Enable true-color support for compatible terminals
vim.opt.termguicolors = true

-- Load a built-in color scheme at startup
vim.cmd.colorscheme("zellner")

vim.lsp.config("ruff", {
    cmd = {
        vim.fn.expand("~/.local/share/nvim/ruff-venv/bin/ruff"),
        "server",
    },
    filetypes = { "python" },
    root_markers = {
        "pyproject.toml",
        "ruff.toml",
        ".ruff.toml",
        ".git",
    },
})

vim.lsp.enable("ruff")

-- Display lint diagnostics
vim.opt.signcolumn = "yes"

vim.diagnostic.config({
    virtual_text = true,
    signs = true,
    underline = true,
})

-- Manual formatting: Space, then f
vim.keymap.set("n", "<Space>f", function()
    vim.lsp.buf.format({
        name = "ruff",
        async = true,
    })
end, { desc = "Format with Ruff" })

-- Show diagnostic near the cursor: Space, then e
vim.keymap.set("n", "<Space>e", function()
    vim.diagnostic.open_float(nil, { scope = "cursor" })
end, { desc = "Show diagnostic" })

-- Format before saving
vim.api.nvim_create_autocmd("BufWritePre", {
    group = vim.api.nvim_create_augroup("RuffFormat", { clear = true }),
    pattern = "*.py",
    callback = function(args)
        if #vim.lsp.get_clients({
            bufnr = args.buf,
            name = "ruff",
        }) > 0 then
            vim.lsp.buf.format({
                bufnr = args.buf,
                name = "ruff",
                async = false,
                timeout_ms = 2000,
            })
        end
    end,
})

-- Python-friendly indentation: four spaces
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4

-- Display indentation guides
require("ibl").setup({
    indent = {
        char = "│",
    },
    scope = {
        enabled = false,
    },
})

vim.keymap.set("n", "<F5>", function()
    local file = vim.fn.expand("%:p")

    if vim.bo.buftype ~= "" or vim.bo.filetype ~= "python" or file == "" then
        vim.notify("Open a named Python file first", vim.log.levels.WARN)
        return
    end

    -- Save before running. If saving fails, execution stops here.
    vim.cmd("write")

    -- Open a terminal below the editor.
    -- vim.cmd("botright 12split")
    vim.cmd("terminal python3 " .. vim.fn.shellescape(file))

    -- Immediately accept keyboard input.
    vim.cmd("startinsert")
end, { desc = "Save and run Python file" })

require("competitest").setup({
    runner_ui = {
        interface = "split",
    },

    split_ui = {
        position = "right",
        relative_to_editor = true,
        total_width = 0.4,
    },

    run_command = {
        python = {
            exec = "python3",
            args = { "$(FNAME)" },
        },
    },

    received_files_extension = "py",
})

-- General Settings --
vim.opt.number = true
vim.opt.mouse = "a"
vim.opt.clipboard = "unnamedplus"
vim.opt.showmatch = true

-- Searching --
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
-- incsearch is already on by default in Neovim

-- Indentation & Tabs --
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.smartindent = true

-- UI & Splits --
vim.cmd.colorscheme("default")
vim.opt.laststatus = 2
vim.opt.splitbelow = true
vim.opt.splitright = true

-- Leader Key --
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local map = vim.keymap.set

-- File Explorer (netrw) --
map("n", "<leader>e",  ":Lexplore<CR>",  { desc = "Toggle side explorer" })
map("n", "<leader>ps", ":Sex<CR>",       { desc = "Horizontal split explorer" })
map("n", "<leader>pv", ":Vex<CR>",       { desc = "Vertical split explorer" })

-- Clear search highlight --
-- Fixed: was shadowed by <leader>h window nav in original .vimrc
map("n", "<leader>nh", ":nohlsearch<CR>", { desc = "Clear search highlights" })

-- Custom Functions --
local ns = vim.api.nvim_create_namespace("timestamp")

local function timestamper(locale, fmt)
    locale = locale or "es_MX.UTF-8"
    fmt = fmt or "%a, %d de %B de %Y, %H:%M:%S %Z"
    local placeholder = "[timestamp]"
    return function()
        local row, col = unpack(vim.api.nvim_win_get_cursor(0))

        vim.api.nvim_buf_set_text(0, row - 1, col, row - 1, col, { placeholder })
        local mark = vim.api.nvim_buf_set_extmark(0, ns, row - 1, col, {})
        vim.system(
            { "env", "LC_TIME=" .. locale, "date", "+" .. fmt },
            { text = true },
            function(result)
                vim.schedule(function()
                    local text = result.stdout:gsub("\n$", "")
                    local pos = vim.api.nvim_buf_get_extmark_by_id(0, ns, mark, {})
                    if #pos == 0 then return end
                    local r, c = pos[1], pos[2]
                    local n = c + #placeholder
                    vim.api.nvim_buf_set_text(0, r, c, r, n, { text })
                end)
            end
        )
    end
end

-- Window Navigation --
map("n", "<leader>h", "<C-w>h", { desc = "Move to left window" })
map("n", "<leader>j", "<C-w>j", { desc = "Move to window below" })
map("n", "<leader>k", "<C-w>k", { desc = "Move to window above" })
map("n", "<leader>l", "<C-w>l", { desc = "Move to right window" })
map("n", "<leader>dt", timestamper())
map("n", "<leader>dtuk", timestamper())

-- Autocommands --
local augroup = vim.api.nvim_create_augroup("user_autocmds", { clear = true })

vim.api.nvim_create_autocmd("BufWritePre", {
    group = augroup,
    pattern = "*",
    callback = function()
        local pos = vim.api.nvim_win_get_cursor(0)
        vim.cmd([[%s/\s\+$//e]])
        vim.api.nvim_win_set_cursor(0, pos)
    end,
    desc = "Strip trailing whitespace on save",
})

-- FZF Setup --
local fzf_path = vim.fn.expand("~/.fzf")  -- expand ~ to full path
if vim.fn.isdirectory(fzf_path) == 1 then
    vim.opt.rtp:append(fzf_path)
    -- Explicitly source fzf.vim to be safe
    local fzf_plugin = fzf_path .. "/plugin/fzf.vim"
    if vim.fn.filereadable(fzf_plugin) == 1 then
        vim.cmd("source " .. fzf_plugin)
    end

    -- Keymaps
    vim.keymap.set("n", "<leader>f", ":FZF<CR>", { desc = "FZF Files" })
end

-- Lazy Setup --
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
vim.opt.rtp:prepend(lazypath)
require("lazy").setup({{"tpope/vim-fugitive"}})
-- FIN

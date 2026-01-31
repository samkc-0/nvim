vim.cmd("syntax on")
vim.cmd("filetype plugin indent on")

vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.number = true
vim.opt.scrolloff = 8
vim.opt.clipboard:append("unnamed")
vim.g.mapleader = " "
vim.keymap.set("n", "<leader>h", "<C-w>h", { desc = "Go to left split" })
vim.keymap.set("n", "<leader>j", "<C-w>j", { desc = "Go to below split" })
vim.keymap.set("n", "<leader>k", "<C-w>k", { desc = "Go to above split" })
vim.keymap.set("n", "<leader>l", "<C-w>l", { desc = "Go to right split" })

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = { "*.sh", "*.bash", "*.zsh" },
  callback = function()
    vim.bo.filetype = "sh"
  end,
})

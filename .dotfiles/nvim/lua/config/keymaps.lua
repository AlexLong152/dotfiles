-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Use Alt+hjkl to navigate between splits
vim.keymap.set("n", "<A-h>", "<C-w>h", { desc = "Go to left window" })
vim.keymap.set("n", "<A-j>", "<C-w>j", { desc = "Go to lower window" })
vim.keymap.set("n", "<A-k>", "<C-w>k", { desc = "Go to upper window" })
vim.keymap.set("n", "<A-l>", "<C-w>l", { desc = "Go to right window" })

-- Map Ctrl+d to trigger digraphs in insert mode
vim.keymap.set("i", "<C-d>", function()
  local key = vim.api.nvim_replace_termcodes("<C-k>", true, false, true)
  vim.api.nvim_feedkeys(key, "n", false)
end, { desc = "Insert digraph", silent = true })

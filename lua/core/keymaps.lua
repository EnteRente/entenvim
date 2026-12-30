local map = vim.keymap.set

map("n", "<leader>e", "<cmd>Explore<cr>", { desc = "Browse the current file's directory" })
map("n", "<leader>h", "<cmd>nohlsearch<cr>", { desc = "Clear search highlighting" })

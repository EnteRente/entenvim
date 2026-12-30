local ok, pick = pcall(require, "mini.pick")
if not ok then
  return
end

pick.setup()
local map = vim.keymap.set
map("n", "<leader>ff", pick.builtin.files, { desc = "Find files" })
map("n", "<leader>fb", pick.builtin.buffers, { desc = "Find buffers" })
map("n", "<leader>fg", pick.builtin.grep_live, { desc = "Search project text" })

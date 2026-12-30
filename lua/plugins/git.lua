local ok, diff = pcall(require, "mini.diff")
if not ok then
  return
end

diff.setup()
vim.keymap.set("n", "<leader>go", function()
  diff.toggle_overlay()
end, { desc = "Toggle Git diff overlay" })

vim.opt.termguicolors = true
vim.opt.laststatus = 3
vim.cmd.colorscheme("mallard")

local ok, statusline = pcall(require, "mini.statusline")
if ok then
  statusline.setup({ use_icons = false })
end

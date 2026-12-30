vim.opt_local.expandtab = true
vim.opt_local.shiftwidth = 2
vim.opt_local.softtabstop = 2
vim.opt_local.wrap = true
vim.opt_local.linebreak = true
vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "") .. "\nsetlocal expandtab< shiftwidth< softtabstop< wrap< linebreak<"

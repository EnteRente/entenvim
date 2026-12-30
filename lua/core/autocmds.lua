local group = vim.api.nvim_create_augroup("Entenvim", { clear = true })

vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  desc = "Briefly highlight copied text",
  callback = function()
    vim.hl.hl_op()
  end,
})

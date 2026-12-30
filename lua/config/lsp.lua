vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("EntenvimLsp", { clear = true }),
  callback = function(event)
    vim.keymap.set("n", "gd", vim.lsp.buf.definition, {
      buffer = event.buf,
      desc = "Go to definition",
    })
  end,
})

for _, name in ipairs({ "clangd", "rust_analyzer", "basedpyright", "gopls" }) do
  local cmd = vim.lsp.config[name].cmd
  if vim.fn.executable(cmd[1]) == 1 then
    vim.lsp.enable(name)
  end
end

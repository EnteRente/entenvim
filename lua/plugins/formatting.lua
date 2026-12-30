local ok, conform = pcall(require, "conform")
if ok then
  conform.setup({
    formatters_by_ft = {
      c = { "clang_format" },
      cpp = { "clang_format" },
      go = { "gofmt" },
      lua = { "stylua" },
      python = { "ruff_format" },
      rust = { "rustfmt" },
      tex = { "latexindent" },
    },
  })
end

vim.keymap.set("n", "<leader>fm", function()
  if ok then
    conform.format({ async = true, lsp_format = "fallback" })
  else
    vim.lsp.buf.format({ async = true })
  end
end, { desc = "Format buffer" })

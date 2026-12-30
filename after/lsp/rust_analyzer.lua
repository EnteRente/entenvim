return {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_dir = function(buf, on_dir)
    local root = vim.fs.root(buf, { "rust-project.json", "Cargo.toml", ".git" })
    -- A rustup proxy is executable even if the project's toolchain lacks the component.
    local binary = vim.uv.fs_realpath(vim.fn.exepath("rust-analyzer"))
    if vim.fs.basename(binary) ~= "rustup" then
      on_dir(root)
      return
    end

    vim.system({ binary, "which", "rust-analyzer" }, { cwd = root }, function(result)
      if result.code == 0 then
        on_dir(root)
      end
    end)
  end,
}

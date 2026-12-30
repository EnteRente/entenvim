local ok, dap = pcall(require, "dap")
if not ok then
  return
end

dap.adapters.python = { type = "executable", command = "debugpy-adapter" }
dap.configurations.python = {
  { name = "Debug current file", type = "python", request = "launch", program = "${file}" },
}

dap.adapters.go = {
  type = "server",
  port = "${port}",
  executable = { command = "dlv", args = { "dap", "--listen=127.0.0.1:${port}" } },
}
dap.configurations.go = {
  { name = "Debug package", type = "go", request = "launch", program = "${fileDirname}" },
}

-- Apple's command line tools expose lldb-dap through xcrun.
if vim.fn.has("mac") == 1 and vim.fn.executable("lldb-dap") == 0 then
  dap.adapters.lldb = { type = "executable", command = "xcrun", args = { "lldb-dap" } }
else
  dap.adapters.lldb = { type = "executable", command = "lldb-dap" }
end

for _, ft in ipairs({ "c", "cpp", "rust" }) do
  dap.configurations[ft] = {
    {
      name = "Launch executable",
      type = "lldb",
      request = "launch",
      cwd = "${workspaceFolder}",
      program = function()
        local path = vim.fn.input("Executable: ", vim.fn.getcwd() .. "/", "file")
        return path ~= "" and path or dap.ABORT
      end,
    },
  }
end

local map = vim.keymap.set
map("n", "<F5>", dap.continue, { desc = "Start or continue debugging" })
map("n", "<F9>", dap.toggle_breakpoint, { desc = "Toggle breakpoint" })
map("n", "<F10>", dap.step_over, { desc = "Step over" })
map("n", "<F11>", dap.step_into, { desc = "Step into" })
map("n", "<S-F11>", dap.step_out, { desc = "Step out" })
map("n", "<S-F5>", dap.terminate, { desc = "Stop debugging" })

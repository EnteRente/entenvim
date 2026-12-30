require("plugins.completion")
require("plugins.treesitter")

local packages = {
  { src = "https://github.com/nvim-mini/mini.nvim" },
  { src = "https://github.com/stevearc/conform.nvim" },
  { src = "https://github.com/mfussenegger/nvim-dap" },
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
}

vim.api.nvim_create_user_command("EntenInstall", function()
  vim.pack.add(packages)
  vim.notify("Restart Neovim to load the plugin configuration.")
end, { desc = "Install Entenvim plugins" })

-- On a fresh profile, keep the built-in features available offline.
local installed = {}
for _, plugin in ipairs(vim.pack.get(nil, { info = false })) do
  installed[plugin.spec.src] = true
end
vim.pack.add(vim.tbl_filter(function(spec)
  return installed[spec.src]
end, packages))

require("plugins.navigation")
require("plugins.obsidian")
require("plugins.git")
require("plugins.formatting")
require("plugins.debugging")
require("plugins.ui")

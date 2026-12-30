local ok, pick = pcall(require, "mini.pick")
if not ok then
  return
end

local function latest_vault()
  local registry = vim.fs.joinpath(vim.env.HOME, "Library/Application Support/obsidian/obsidian.json")
  if vim.fn.filereadable(registry) == 0 then
    return
  end
  local valid, data = pcall(vim.json.decode, table.concat(vim.fn.readfile(registry), "\n"))
  local latest
  for _, vault in pairs(valid and data.vaults or {}) do
    if vim.fn.isdirectory(vault.path) == 1 and (not latest or vault.ts > latest.ts) then
      latest = vault
    end
  end
  return latest and latest.path
end

local function vault_path(quiet)
  local path = vim.env.OBSIDIAN_VAULT or latest_vault()
  if path and vim.fn.isdirectory(path) == 1 then
    return path
  end
  if not quiet then
    vim.notify("Set OBSIDIAN_VAULT to your vault directory.", vim.log.levels.WARN)
  end
end

local function visible(path)
  return not vim.startswith(vim.fs.basename(path), ".")
end

local function notes(root)
  local paths = {}
  for path, kind in vim.fs.dir(root, { depth = math.huge, skip = visible }) do
    if kind == "file" and path:match("%.md$") and visible(path) then
      paths[#paths + 1] = path
    end
  end
  return paths
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("EntenvimObsidian", { clear = true }),
  pattern = "markdown",
  callback = function(event)
    local root = vault_path(true)
    local file = vim.api.nvim_buf_get_name(event.buf)
    if root and file ~= "" and vim.fs.relpath(root, file) then
      require("config.wikilinks").attach(event.buf, root, notes)
    end
  end,
})

local function find_notes(search_text)
  local root = vault_path()
  if not root then
    return
  end

  local source = { cwd = root, name = search_text and "Search notes" or "Obsidian notes" }
  if search_text and vim.fn.executable("rg") == 1 then
    return pick.builtin.grep_live({ tool = "rg", globs = { "*.md" }, method = "plain" }, { source = source })
  end

  -- The vault need not be a Git repository. Skip hidden directories and attachments.
  source.items = notes(root)
  if search_text then
    local items = {}
    for _, path in ipairs(source.items) do
      local file = vim.fs.joinpath(root, path)
      for line, text in ipairs(vim.fn.readfile(file)) do
        if text:find("%S") then
          items[#items + 1] = { path = file, lnum = line, text = path .. " │ " .. text }
        end
      end
    end
    source.items = items
  end
  pick.start({ source = source })
end

local function new_note()
  local root = vault_path()
  if not root then
    return
  end
  vim.ui.input({ prompt = "Note title: " }, function(title)
    title = vim.trim(title or ""):gsub("%.md$", "")
    if title == "" then
      return
    end
    if title:find("/") or vim.startswith(title, ".") then
      vim.notify("Use a note title without folders or a leading dot.", vim.log.levels.WARN)
      return
    end
    vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(root, title .. ".md")))
  end)
end

vim.api.nvim_create_user_command("Obsidian", function()
  find_notes(false)
end, { desc = "Open an Obsidian note" })

vim.keymap.set("n", "<leader>oo", "<cmd>Obsidian<cr>", { desc = "Open an Obsidian note" })
vim.keymap.set("n", "<leader>og", function()
  find_notes(true)
end, { desc = "Search Obsidian notes" })
vim.keymap.set("n", "<leader>on", new_note, { desc = "New Obsidian note" })

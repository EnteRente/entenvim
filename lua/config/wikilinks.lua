local M = {}

-- Keep paths for duplicate titles so a completed link always has one target.
local function index(paths)
  local by_title, entries = {}, {}
  for _, path in ipairs(paths) do
    local stem = path:sub(1, -4)
    local title = vim.fs.basename(stem)
    local key = vim.fn.tolower(title)
    by_title[key] = by_title[key] or {}
    table.insert(by_title[key], path)
    entries[#entries + 1] = { path = path, stem = stem, title = title, key = key }
  end
  return { entries = entries, by_title = by_title }
end

local function resolve(notes, target)
  target = vim.fn.tolower(vim.trim(target)):gsub("%.md$", "")
  if target == "" then
    return { "" } -- A heading in the current buffer.
  end
  if not target:find("/", 1, true) then
    return notes.by_title[target] or {}
  end
  local paths = {}
  for _, entry in ipairs(notes.entries) do
    local stem = vim.fn.tolower(entry.stem)
    if stem == target then
      return { entry.path }
    elseif vim.endswith(stem, "/" .. target) then
      paths[#paths + 1] = entry.path
    end
  end
  return paths
end

local function anchors(lines)
  local result = {}
  for number, line in ipairs(lines) do
    local label = line:match("^%s*#+%s+(.+)") or line:match("(%^[%w%-]+)%s*$")
    if label then
      result[#result + 1] = { label = vim.trim(label), line = number }
    end
  end
  return result
end

local function open_note(root, path, anchor)
  if not path then return end
  if path ~= "" then
    vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(root, path)))
  end
  if anchor == "" then return end

  for _, item in ipairs(anchors(vim.api.nvim_buf_get_lines(0, 0, -1, false))) do
    if vim.fn.tolower(item.label) == vim.fn.tolower(anchor) then
      if path == "" then vim.cmd("normal! m'") end
      vim.api.nvim_win_set_cursor(0, { item.line, 0 })
      vim.cmd("normal! zv")
      return
    end
  end
  vim.notify("Heading or block not found: " .. anchor, vim.log.levels.WARN)
end

local function follow(root, list_notes)
  local line, col = vim.api.nvim_get_current_line(), vim.fn.col(".")
  for first, link, last in line:gmatch("()%[%[([^%[%]]-)%]%]()") do
    if first <= col and col < last then
      local target, anchor = link:match("^([^#|]*)#?([^|]*)")
      local paths = resolve(index(list_notes(root)), target)
      if #paths == 0 then
        vim.notify("Note not found: " .. target, vim.log.levels.WARN)
      elseif #paths == 1 then
        open_note(root, paths[1], anchor)
      else
        require("mini.pick").ui_select(paths, { prompt = "Choose note" }, function(path)
          open_note(root, path, anchor)
        end)
      end
      return
    end
  end
  vim.cmd("normal! gf")
end

local function complete(root, get_index)
  local line, col = vim.api.nvim_get_current_line(), vim.fn.col(".")
  local start, text = line:sub(1, col - 1):match("%[%[()([^%[%]|]*)$")
  if not start then return end

  local notes, items = get_index(), {}
  local suffix = line:sub(col)
  local close = "]]"
  if suffix:match("^[|#]") or vim.startswith(suffix, "]]") then
    close = ""
  elseif vim.startswith(suffix, "]") then
    close = "]"
  end
  local function add(word, menu)
    items[#items + 1] = { word = word .. close, abbr = word, menu = menu, icase = 1 }
  end

  local target = text:match("^(.-)#")
  if target then
    local paths = resolve(notes, target)
    if #paths ~= 1 then return end
    start = start + #target + 1
    local file = paths[1] == "" and vim.api.nvim_get_current_buf() or vim.fs.joinpath(root, paths[1])
    if vim.fn.bufloaded(file) == 0 and vim.fn.filereadable(file) == 0 then return end
    local lines = vim.fn.bufloaded(file) == 1 and vim.fn.getbufline(file, 1, "$") or vim.fn.readfile(file)
    for _, item in ipairs(anchors(lines)) do
      add(item.label, "§")
    end
  else
    for _, entry in ipairs(notes.entries) do
      local use_path = #notes.by_title[entry.key] > 1 or text:find("/", 1, true)
      add(use_path and entry.stem or entry.title, vim.fs.dirname(entry.path))
    end
  end
  if #items > 0 then
    vim.fn.complete(start, items)
  end
end

function M.attach(buf, root, list_notes)
  -- Match the title even when completion needs to insert a folder prefix.
  vim.opt_local.completeopt:append("fuzzy")

  -- Share a snapshot while typing a link, then pick up file changes on the next insert.
  local snapshot
  local function trigger()
    complete(root, function()
      snapshot = snapshot or index(list_notes(root))
      return snapshot
    end)
  end

  local group = vim.api.nvim_create_augroup("EntenvimWikilinks", { clear = false })
  vim.api.nvim_clear_autocmds({ group = group, buffer = buf })
  vim.api.nvim_create_autocmd("TextChangedI", { group = group, buffer = buf, callback = trigger })
  vim.api.nvim_create_autocmd("InsertLeave", {
    group = group, buffer = buf,
    callback = function() snapshot = nil end,
  })
  vim.keymap.set("i", "<C-Space>", trigger, { buffer = buf, desc = "Complete wikilink" })
  vim.keymap.set("n", "gf", function()
    follow(root, list_notes)
  end, { buffer = buf, desc = "Follow wikilink or file" })
end

return M

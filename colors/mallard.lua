-- Mallard at dusk
vim.o.background = "dark"
vim.cmd("highlight clear")
vim.g.colors_name = "mallard"

local p = {
  pond = "#101e22",
  surface = "#192d31",
  ripple = "#244146",
  selection = "#30545b",
  muted = "#87a6a4",
  feather = "#e7ebe1",
  mallard = "#66d9ac",
  reed = "#bddc89",
  bill = "#ffca62",
  chestnut = "#eda77e",
  wing = "#92baff",
  iris = "#c4b1f5",
  coral = "#ff9087",
}

local groups = {
  Normal = { fg = p.feather, bg = p.pond },
  NormalFloat = { fg = p.feather, bg = p.surface },
  FloatBorder = { fg = p.mallard, bg = p.surface },
  FloatTitle = { fg = p.bill, bg = p.surface, bold = true },
  WinSeparator = { fg = p.ripple },
  LineNr = { fg = p.muted },
  CursorLineNr = { fg = p.bill, bold = true },
  CursorLine = { bg = p.surface },
  ColorColumn = { bg = p.surface },
  SignColumn = { bg = p.pond },
  NonText = { fg = p.selection },
  Visual = { bg = p.selection },
  Search = { fg = p.pond, bg = p.reed },
  IncSearch = { fg = p.pond, bg = p.bill, bold = true },
  CurSearch = { link = "IncSearch" },
  MatchParen = { fg = p.bill, bg = p.ripple, bold = true },
  Pmenu = { link = "NormalFloat" },
  PmenuSel = { fg = p.pond, bg = p.mallard, bold = true },
  PmenuMatch = { fg = p.bill, bold = true },
  PmenuMatchSel = { fg = p.pond, underline = true },
  PmenuSbar = { bg = p.ripple },
  PmenuThumb = { bg = p.muted },
  StatusLine = { fg = p.feather, bg = p.ripple },
  StatusLineNC = { fg = p.muted, bg = p.surface },
  TabLine = { link = "StatusLineNC" },
  TabLineSel = { link = "PmenuSel" },
  TabLineFill = { bg = p.pond },
  Folded = { fg = p.muted, bg = p.surface },
  Directory = { fg = p.mallard, bold = true },
  Title = { fg = p.bill, bold = true },
  MoreMsg = { fg = p.mallard },
  Question = { fg = p.mallard },
  WarningMsg = { fg = p.bill },
  ErrorMsg = { fg = p.coral, bold = true },

  Comment = { fg = p.muted, italic = true },
  Identifier = { fg = p.feather },
  Statement = { fg = p.mallard, bold = true },
  Keyword = { link = "Statement" },
  Operator = { fg = p.mallard },
  Function = { fg = p.wing },
  Type = { fg = p.bill },
  Constant = { fg = p.chestnut },
  String = { fg = p.reed },
  Special = { fg = p.bill },
  PreProc = { fg = p.iris },
  Delimiter = { fg = p.muted },
  Todo = { fg = p.pond, bg = p.bill, bold = true },
  Error = { fg = p.coral },
  ["@variable"] = { link = "Identifier" },
  ["@variable.builtin"] = { fg = p.iris, italic = true },
  ["@variable.parameter"] = { fg = p.chestnut },
  ["@property"] = { fg = p.feather },
  ["@markup.heading"] = { link = "Title" },

  Added = { fg = p.mallard },
  Changed = { fg = p.wing },
  Removed = { fg = p.coral },
  DiffAdd = { bg = "#193e34" },
  DiffChange = { bg = "#1c3548" },
  DiffText = { bg = "#2d506b" },
  DiffDelete = { fg = p.coral, bg = "#44292c" },

  MiniStatuslineFilename = { fg = p.feather, bg = p.surface },
  MiniStatuslineModeNormal = { fg = p.pond, bg = p.mallard, bold = true },
  MiniStatuslineModeInsert = { fg = p.pond, bg = p.wing, bold = true },
  MiniStatuslineModeVisual = { fg = p.pond, bg = p.iris, bold = true },
  MiniStatuslineModeReplace = { fg = p.pond, bg = p.coral, bold = true },
  MiniStatuslineModeCommand = { fg = p.pond, bg = p.bill, bold = true },
  MiniStatuslineModeOther = { fg = p.pond, bg = p.chestnut, bold = true },
  MiniPickMatchCurrent = { bg = p.ripple },
  MiniPickMatchRanges = { fg = p.bill, bold = true },
}

for severity, color in pairs({ Error = p.coral, Warn = p.bill, Info = p.wing, Hint = p.mallard, Ok = p.reed }) do
  groups["Diagnostic" .. severity] = { fg = color }
  groups["DiagnosticUnderline" .. severity] = { sp = color, undercurl = true }
end

for name, style in pairs(groups) do
  vim.api.nvim_set_hl(0, name, style)
end

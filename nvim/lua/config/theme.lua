local c = {
  bg = "#282c34",
  side = "#21252b",
  fg = "#abb2bf",
  dim = "#7f848e",
  faint = "#4b5263",
  guide = "#343944",
  green = "#98c379",
  blue = "#7aa6da",
  red = "#e06c75",
  yellow = "#e5c07b",
}

require("onedark").setup({ style = "dark", code_style = { comments = "italic" } })
require("onedark").load()

local hl = function(name, spec) vim.api.nvim_set_hl(0, name, spec) end

hl("LineNr", { fg = c.faint })
hl("CursorLineNr", { fg = c.fg })
hl("WinBar", { bg = c.bg })
hl("WinBarNC", { bg = c.bg })
hl("WinSeparator", { fg = c.side })
hl("StatusLine", { fg = c.dim, bg = c.bg })
hl("StatusLineNC", { fg = c.dim, bg = c.bg })
hl("NormalFloat", { fg = c.fg, bg = c.side })
hl("FloatBorder", { fg = "#3e4451", bg = c.side })
hl("SnacksIndent", { fg = c.guide })
hl("GitSignsAdd", { fg = c.green })
hl("GitSignsChange", { fg = c.blue })
hl("GitSignsDelete", { fg = c.red })

hl("StlDim", { fg = c.dim, bg = c.bg })
hl("StlFile", { fg = c.fg, bg = c.bg })
hl("StlInsert", { fg = c.green, bg = c.bg })
hl("StlVisual", { fg = "#c678dd", bg = c.bg })
hl("StlModified", { fg = c.yellow, bg = c.bg })
hl("StlError", { fg = c.red, bg = c.bg })
hl("StlWarn", { fg = c.yellow, bg = c.bg })

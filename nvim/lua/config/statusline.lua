local modes = {
  n = { "NORMAL", "StlDim" },
  i = { "INSERT", "StlInsert" },
  v = { "VISUAL", "StlVisual" },
  V = { "V-LINE", "StlVisual" },
  ["\22"] = { "V-BLOCK", "StlVisual" },
  c = { "COMMAND", "StlDim" },
  R = { "REPLACE", "StlWarn" },
  t = { "TERMINAL", "StlInsert" },
}

local function diagnostics()
  local counts = vim.diagnostic.count(0)
  local parts = {}
  local e, w = counts[vim.diagnostic.severity.ERROR], counts[vim.diagnostic.severity.WARN]
  if e then table.insert(parts, "%#StlError#● " .. e) end
  if w then table.insert(parts, "%#StlWarn#▲ " .. w) end
  return table.concat(parts, " ")
end

local function debug_status()
  local status = package.loaded.dap and require("dap").status() or ""
  return status ~= "" and "%#StlWarn#⏵ " .. status .. "  " or ""
end

function _G.herdr_statusline()
  local mode = modes[vim.api.nvim_get_mode().mode:sub(1, 1)] or { "NORMAL", "StlDim" }
  local name = vim.fn.expand("%:t")
  local dir = vim.fn.expand("%:~:.:h")
  local branch = vim.b.gitsigns_head
  return table.concat({
    "  %#" .. mode[2] .. "#" .. mode[1],
    "  %#StlFile#" .. (name ~= "" and name or "[No Name]"),
    vim.bo.modified and " %#StlModified#●" or "",
    (dir ~= "." and name ~= "") and "  %#StlDim#" .. dir or "",
    "%=",
    debug_status(),
    diagnostics(),
    branch and "  %#StlDim#⎇ " .. branch or "",
    "  %#StlDim#" .. vim.bo.filetype,
    "  %l:%c  ",
  })
end

vim.o.statusline = "%!v:lua.herdr_statusline()"
